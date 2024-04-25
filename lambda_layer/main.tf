#define variables
locals {
  layer_zip_name    = "lambda_layer.zip"
  layer_name        = "lambda_layer_${var.project}"
  requirements_name = "requirements.txt"
  requirements_path = "src/${local.requirements_name}"
}

# create zip file from requirements.txt. Triggers only when the file is updated
resource "null_resource" "lambda_layer_files" {
  triggers = {
    requirements = filesha1(local.requirements_path)
  }
  # the command to install python and dependencies to the machine and zips
  provisioner "local-exec" {
    working_dir = path.module
    command     = <<EOT
      rm -rf layer/python
      mkdir -p layer/python
      pip3 install -r ../${local.requirements_path} -t layer/python
    EOT
  }
}

data "archive_file" "lambda_layer_archive" {
  type        = "zip"
  source_dir  = "${path.module}/layer"
  output_path = "${path.module}/layer.zip"

  depends_on = [
    null_resource.lambda_layer_files
  ]
}

# create lambda layer
resource "aws_lambda_layer_version" "lambda_layer" {
  layer_name          = local.layer_name
  filename            = data.archive_file.lambda_layer_archive.output_path
  compatible_runtimes = [var.python_version]
  source_code_hash    = data.archive_file.lambda_layer_archive.output_base64sha256
  depends_on          = [data.archive_file.lambda_layer_archive]
}
