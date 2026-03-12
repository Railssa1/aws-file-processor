# Cria um bucket no s3
resource "aws_s3_bucket" "file-events" {
  bucket = var.bucket_name
}

# Cria uma função lambda
resource "aws_lambda_function" "file-processor" {
  function_name = "file-processor"

  runtime = "nodejs20.x"
  handler = "index.handler"

  role = aws_iam_role.file-role.arn

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}

# Cria uma policy que permite a lambda ler arquivos do s3
# E escrever logs
resource "aws_iam_policy" "file-processor-policy" {
  name = "file-processor-policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = "${aws_s3_bucket.file-events.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:CreateLogEvents",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      },
    ]
  })
}

# Cria a role 
resource "aws_iam_role" "file-role" {
  name = "file-processor-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Anexa a role a policy
resource "aws_iam_role_policy_attachment" "file_processor_attach" {
  role       = aws_iam_role.file-role.name
  policy_arn = aws_iam_policy.file-processor-policy.arn
}

# Permissão para o s3 chamar a lambda
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.file-processor.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.file-events.arn
}

# Triggar a lambda quando tiver o upload de um arquivo
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.file-events.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.file-processor.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
  }

  depends_on = [aws_lambda_permission.allow_s3]
}

# Responsável por zipar o código js
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "../app"
  output_path = "lambda.zip"
}
