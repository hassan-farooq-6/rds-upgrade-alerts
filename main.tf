# --- 1. SNS Topic for Alerts ---
resource "aws_sns_topic" "rds_alerts" {
  name = "rds-upgrade-alerts"
}

# --- 2. Email Subscription ---
resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.rds_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# --- 3. SNS Topic Policy (CRITICAL STEP) ---
# Allows RDS and EventBridge to send messages to this topic
resource "aws_sns_topic_policy" "default" {
  arn = aws_sns_topic.rds_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "Allow_RDS_and_Events"
        Effect    = "Allow"
        Principal = {
          Service = ["rds.amazonaws.com", "events.amazonaws.com"]
        }
        Action    = "SNS:Publish"
        Resource  = aws_sns_topic.rds_alerts.arn
      }
    ]
  })
}

# --- 4. The Test Database ---
# Using Free Tier eligible settings where possible
resource "aws_db_instance" "test_db" {
  identifier        = var.db_name
  engine            = "mysql"
  engine_version    = "8.0" 
  instance_class    = "db.t3.micro" 
  allocated_storage = 20
  username          = "admin"
  password          = "TestPassword123!" 
  
  # --- NEW LINE: Connect to the network we just created ---
  db_subnet_group_name = aws_db_subnet_group.rds_subnet_group.name
  # ------------------------------------------------------

  auto_minor_version_upgrade = true
  maintenance_window         = "Mon:03:00-Mon:04:00" 
  skip_final_snapshot        = true 
  publicly_accessible        = false
}