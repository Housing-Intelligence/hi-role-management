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

resource "aws_iam_instance_profile" "kubernetes-node-profile" {
  name = "kubernetes-node-profile"
  role = aws_iam_role.kubernetes_node.name
}