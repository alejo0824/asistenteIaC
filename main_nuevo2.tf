provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

locals {
  lambda_log_group_arn = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${aws_lambda_function.generar_reporte.function_name}"
}

resource "aws_s3_bucket" "reportes" {
  bucket = "demo-reportes-diarios"
  tags   = var.common_tags
}

resource "aws_s3_bucket_ownership_controls" "reportes" {
  bucket = aws_s3_bucket.reportes.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "reportes" {
  bucket                  = aws_s3_bucket.reportes.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "reportes" {
  bucket = aws_s3_bucket.reportes.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "reportes" {
  bucket = aws_s3_bucket.reportes.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

resource "aws_s3_bucket_logging" "reportes" {
  bucket        = aws_s3_bucket.reportes.id
  target_bucket = var.log_bucket_name
  target_prefix = "${aws_s3_bucket.reportes.id}/"
}

resource "aws_s3_bucket_lifecycle_configuration" "reportes" {
  bucket = aws_s3_bucket.reportes.id

  rule {
    id     = "limpieza-reportes"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = var.reportes_noncurrent_days
    }
  }

  depends_on = [aws_s3_bucket_versioning.reportes]
}

resource "aws_iam_role" "lambda_reportes" {
  name = "lambda-reportes-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
  tags = var.common_tags
}

resource "aws_iam_role_policy" "lambda_reportes" {
  name = "lambda-reportes-policy"
  role = aws_iam_role.lambda_reportes.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "EscribirReportes"
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${aws_s3_bucket.reportes.arn}/*"
      },
      {
        Sid      = "UsarClaveKms"
        Effect   = "Allow"
        Action   = ["kms:Decrypt", "kms:GenerateDataKey"]
        Resource = var.kms_key_arn
      },
      {
        Sid      = "LeerParametroSecreto"
        Effect   = "Allow"
        Action   = ["ssm:GetParameter"]
        Resource = "arn:aws:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter${var.db_password_param_name}"
      },
      {
        Sid      = "EnviarADlq"
        Effect   = "Allow"
        Action   = ["sqs:SendMessage"]
        Resource = var.dlq_arn
      },
      # X-Ray no admite permisos a nivel de recurso para estas acciones:
      # "*" es el unico valor de Resource valido para PutTraceSegments y PutTelemetryRecords.
      {
        Sid      = "EscribirTrazasXray"
        Effect   = "Allow"
        Action   = ["xray:PutTraceSegments", "xray:PutTelemetryRecords"]
        Resource = "*"
      },
      {
        Sid      = "CrearLogGroup"
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup"]
        Resource = local.lambda_log_group_arn
      },
      {
        Sid      = "EscribirLogs"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "${local.lambda_log_group_arn}:*"
      }
    ]
  })
}

resource "aws_lambda_function" "generar_reporte" {
  function_name                  = "generar-reporte"
  role                           = aws_iam_role.lambda_reportes.arn
  handler                        = "index.handler"
  runtime                        = "nodejs22.x"
  filename                       = "build/generar-reporte.zip"
  source_code_hash               = filebase64sha256("build/generar-reporte.zip")
  publish                        = true
  kms_key_arn                    = var.kms_key_arn
  reserved_concurrent_executions = var.reserved_concurrency
  code_signing_config_arn        = var.code_signing_config_arn
  tags                           = var.common_tags
  environment {
    variables = {
      DB_PASSWORD_PARAM = var.db_password_param_name
      BUCKET            = aws_s3_bucket.reportes.id
    }
  }
  tracing_config {
    mode = "Active"
  }
  dead_letter_config {
    target_arn = var.dlq_arn
  }
}

resource "aws_lambda_alias" "generar_reporte" {
  name             = "live"
  function_name    = aws_lambda_function.generar_reporte.function_name
  function_version = aws_lambda_function.generar_reporte.version
}

resource "aws_cloudwatch_event_rule" "diario" {
  name                = "generar-reporte-diario"
  schedule_expression = "cron(0 11 * * ? *)"
  tags                = var.common_tags
}

resource "aws_cloudwatch_event_target" "diario_lambda" {
  rule = aws_cloudwatch_event_rule.diario.name
  arn  = aws_lambda_alias.generar_reporte.arn
}

resource "aws_lambda_permission" "eventbridge" {
  statement_id  = "AllowEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_alias.generar_reporte.arn
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.diario.arn
}