resource "aws_kms_key" "main" {
  description             = "Encryption key for ${var.client_name}-${var.environment}"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.client_name}-${var.environment}"
  target_key_id = aws_kms_key.main.key_id
}