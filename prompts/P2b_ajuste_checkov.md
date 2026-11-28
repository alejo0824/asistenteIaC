Checkov reporta estos incumplimientos en tu archivo corregido:

[heck: CKV_AWS_50: "X-Ray tracing is enabled for Lambda"
        FAILED for resource: aws_lambda_function.generar_reporte
        File: /main_nuevo.tf:110-126
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-serverless-policies/bc-aws-serverless-4
Check: CKV_AWS_117: "Ensure that AWS Lambda function is configured inside a VPC"
        FAILED for resource: aws_lambda_function.generar_reporte
        File: /main_nuevo.tf:110-126
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-general-policies/ensure-that-aws-lambda-function-is-configured-inside-a-vpc-1
Check: CKV_AWS_116: "Ensure that AWS Lambda function is configured for a Dead Letter Queue(DLQ)"
        FAILED for resource: aws_lambda_function.generar_reporte
        File: /main_nuevo.tf:110-126
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-general-policies/ensure-that-aws-lambda-function-is-configured-for-a-dead-letter-queue-dlq
Check: CKV_AWS_272: "Ensure AWS Lambda function is configured to validate code-signing"
        FAILED for resource: aws_lambda_function.generar_reporte
        File: /main_nuevo.tf:110-126
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-general-policies/bc-aws-272
Check: CKV_AWS_115: "Ensure that AWS Lambda function is configured for function-level concurrent execution limit"
        FAILED for resource: aws_lambda_function.generar_reporte
        File: /main_nuevo.tf:110-126
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-general-policies/ensure-that-aws-lambda-function-is-configured-for-function-level-concurrent-execution-limit
Check: CKV2_AWS_62: "Ensure S3 buckets should have event notifications enabled"
        FAILED for resource: aws_s3_bucket.reportes
        File: /main_nuevo.tf:11-14
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-logging-policies/bc-aws-2-62
Check: CKV2_AWS_61: "Ensure that an S3 bucket has a lifecycle configuration"
        FAILED for resource: aws_s3_bucket.reportes
        File: /main_nuevo.tf:11-14
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-logging-policies/bc-aws-2-61
Check: CKV_AWS_144: "Ensure that S3 bucket has cross-region replication enabled"
        FAILED for resource: aws_s3_bucket.reportes
        File: /main_nuevo.tf:11-14
        Guide: https://docs.prismacloud.io/en/enterprise-edition/policy-reference/aws-policies/aws-general-policies/ensure-that-s3-bucket-has-cross-region-replication-enabled
]

Corrige solo los que se puedan resolver con la información disponible y sin checkov:skip. Para lo que falte (por ejemplo el ARN de la DLQ o la concurrencia reservada) usa variables. Devuelve el archivo completo y una lista de lo que queda pendiente para decisión humana.