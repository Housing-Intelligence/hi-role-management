resource "aws_iam_role" "kubernetes_node" {
  name = "kubernetes-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role = aws_iam_role.kubernetes_node.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role_policy" "kubernetes_join_parameter" {
  name = "kubernetes-join-parameter-access"
  role = aws_iam_role.kubernetes_node.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:PutParameter"
        ]
        Resource = "arn:aws:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter/kubernetes/*/join-command"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "kubernetes-node-profile" {
  name = "kubernetes-node-profile"
  role = aws_iam_role.kubernetes_node.name
}