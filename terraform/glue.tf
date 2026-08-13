resource "aws_glue_catalog_database" "dive_etl" {
  name = "nds-glue"
}

resource "aws_glue_job" "transform" {
  name     = "rightransform"
  role_arn = aws_iam_role.glue.arn

  command {
    name            = "glueetl"
    script_location = "s3://${aws_s3_bucket.dive_data.bucket}/scripts/transform.py"
    python_version  = "3"
  }

  glue_version      = "5.0"   # pinned - keeps Iceberg tables at V2 for Athena compatibility
  worker_type       = "G.1X"
  number_of_workers = 2

  default_arguments = {
    "--enable-glue-datacatalog" = "true"
    "--datalake-formats"        = "iceberg"
    "--job-language"            = "python"
  }
}   