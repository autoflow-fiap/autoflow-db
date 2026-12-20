resource "aws_dynamodb_table" "autoflow_users" {
  name                        = "autoflow-users"
  billing_mode                = "PROVISIONED"
  read_capacity               = 5
  write_capacity              = 5
  hash_key                    = "cpfCnpj"
  deletion_protection_enabled = false

  attribute {
    name = "cpfCnpj"
    type = "S"
  }

  server_side_encryption {
    enabled = false
  }

  point_in_time_recovery {
    enabled = false
  }

  tags = {
    Name = "autoflow-users"
  }
}

resource "aws_dynamodb_table" "autoflow_execucao" {
  name                        = "autoflow-execucao"
  billing_mode                = "PROVISIONED"
  read_capacity               = 5
  write_capacity              = 5
  hash_key                    = "pk"
  range_key                   = "sk"
  deletion_protection_enabled = false

  attribute {
    name = "pk"
    type = "S"
  }

  attribute {
    name = "sk"
    type = "S"
  }

  attribute {
    name = "pendente"
    type = "S"
  }

  attribute {
    name = "proximoEnvio"
    type = "S"
  }

  global_secondary_index {
    name               = "pendentes-idx"
    hash_key           = "pendente"
    range_key          = "proximoEnvio"
    projection_type    = "ALL"
    read_capacity      = 5
    write_capacity     = 5
  }

  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = false
  }

  tags = {
    Name = "autoflow-execucao"
  }
}