# Reference existing AWS IAM OIDC provider (already exists from previous setup)
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# IAM Role that GitHub Actions assumes
# Note: This role already exists - import it with: terraform import aws_iam_role.github_actions GitHubActionsOIDCRole
resource "aws_iam_role" "github_actions" {
  name = "GitHubActionsOIDCRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = data.aws_iam_openid_connect_provider.github.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }
        StringLike = {
          "token.actions.githubusercontent.com:sub" = "repo:hassan-farooq-6/rds-upgrade-alerts:*"
        }
      }
    }]
  })
}

# Attach permissions (adjust as needed for RDS, SNS, EventBridge, VPC)
resource "aws_iam_role_policy_attachment" "github_actions_admin" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

output "github_role_arn" {
  value = aws_iam_role.github_actions.arn
}
