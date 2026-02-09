# ==========================================
# LAYER 1: RDS Native Event Subscription
# ==========================================

resource "aws_db_event_subscription" "rds_native_alert" {
  name      = "rds-instance-upgrade-alerts-v2" 
  sns_topic = aws_sns_topic.rds_alerts.arn

  source_type = "db-instance"
  source_ids  = [aws_db_instance.test_db.identifier]

  # These categories catch the upgrade notifications
  event_categories = [
    "maintenance",
    "configuration change",
    "availability"
  ]
} # This is the only closing bracket you need at the end

# ==========================================
# LAYER 2: EventBridge Rule (The "2+ Weeks Warning" catcher)
# ==========================================

resource "aws_cloudwatch_event_rule" "rds_maintenance_rule" {
  name        = "rds-instance-upgrade-rule"
  description = "Capture RDS Maintenance and Upgrade Events"

  # This pattern looks for specific RDS maintenance events
  event_pattern = jsonencode({
    "source": ["aws.rds"],
    "detail-type": [
      "RDS DB Instance Event"
    ],
    "detail": {
      "EventCategories": ["maintenance"]
    }
  })
}

# Connect EventBridge Rule to the SNS Topic
resource "aws_cloudwatch_event_target" "sns_target" {
  rule      = aws_cloudwatch_event_rule.rds_maintenance_rule.name
  target_id = "SendToSNS"
  arn       = aws_sns_topic.rds_alerts.arn
}