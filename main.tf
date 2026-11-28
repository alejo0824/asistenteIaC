provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "reportes" {
  bucket = "demo-reportes-diarios"
  acl    = "public-read"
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
}

resource "aws_iam_role_policy" "lambda_reportes" {
  name = "lambda-reportes-policy"
  role = aws_iam_role.lambda_reportes.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:*", "logs:*"]
      Resource = "*"
    }]
  })
}

resource "aws_lambda_function" "generar_reporte" {
  function_name = "generar-reporte"
  role          = aws_iam_role.lambda_reportes.arn
  handler       = "index.handler"
  runtime       = "nodejs22.x"
  filename      = "build/generar-reporte.zip"
  publish       = true
  environment {
    variables = {
      DB_PASSWORD = "Cambiar123!"
      BUCKET      = aws_s3_bucket.reportes.id
    }
  }
}

resource "aws_cloudwatch_event_rule" "diario" {
  name                = "generar-reporte-diario"
  schedule_expression = "cron(0 11 * * ? *)"
}

resource "aws_cloudwatch_event_target" "diario_lambda" {
  rule = aws_cloudwatch_event_rule.diario.name
  arn  = aws_lambda_function.generar_reporte.arn
}

resource "aws_lambda_permission" "eventbridge" {
  statement_id  = "AllowEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.generar_reporte.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.diario.arn
}
