resource "aws_kinesis_firehose_delivery_stream" "dive_events" {
  name        = "firehose-dive-events"
  destination = "extended_s3"

  kinesis_source_configuration {
    kinesis_stream_arn = aws_kinesis_stream.dive_events.arn
    role_arn           = aws_iam_role.firehose.arn
  }

  extended_s3_configuration {
    role_arn             = aws_iam_role.firehose.arn
    bucket_arn           = aws_s3_bucket.data.arn
    prefix               = "raw/event_date=!{timestamp:yyyy-MM-dd}/"
    error_output_prefix  = "raw-errors/!{firehose:error-output-type}/"
    buffering_interval   = 60
    custom_time_zone     = "America/New_York"
  }
}
