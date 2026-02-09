# Reference existing AWS IAM OIDC provider (already exists from previous setup)
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# Reference existing IAM Role (already exists from previous setup)
data "aws_iam_role" "github_actions" {
  name = "GitHubActionsOIDCRole"
}

output "github_role_arn" {
  value = data.aws_iam_role.github_actions.arn
}
