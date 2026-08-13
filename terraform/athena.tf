resource "aws_athena_workgroup" "dive_query" {
  name = "nds-athena"

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    bytes_scanned_cutoff_per_query = 1073741824  # 1 GB cap per query

    result_configuration {
      output_location = "s3://${aws_s3_bucket.dive_data.bucket}/athena-results/"

      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }

    engine_version {
      selected_engine_version = "Athena engine version 3"
    }
  }
}