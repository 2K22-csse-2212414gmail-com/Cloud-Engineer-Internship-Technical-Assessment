provider "aws" { region = "us-east-1" }
variable "resource_prefix" {}


resource "aws_sns_topic" "billing_topic" { name = "${var.resource_prefix}_billing_topic" }


resource "aws_cloudwatch_metric_alarm" "billing_alarm" {
alarm_name = "${var.resource_prefix}_billing_alarm_100INR"
alarm_description = "Alert when estimated charges exceed 100 INR"
namespace = "AWS/Billing"
metric_name = "EstimatedCharges"
statistic = "Maximum"
period = 21600
evaluation_periods = 1
threshold = 100
comparison_operator = "GreaterThanOrEqualToThreshold"
alarm_actions = [aws_sns_topic.billing_topic.arn]
dimensions = { Currency = "INR" }
}


output "sns_topic_arn" { value = aws_sns_topic.billing_topic.arn }