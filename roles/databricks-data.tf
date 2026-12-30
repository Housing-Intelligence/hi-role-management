variable "databricks_external_id" {
  type = string
}

resource "aws_iam_role_policy" "databricks_s3" {
  name = "databricks-housing-s3-policy"
  role = aws_iam_role.databricks_data.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:ListBucketMultipartUploads",
          "s3:GetBucketNotification",
          "s3:PutBucketNotification"
        ]
        Resource = "arn:aws:s3:::housing-intelligence-data1"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListMultipartUploadParts",
          "s3:AbortMultipartUpload"
        ]
        Resource = [
          "arn:aws:s3:::housing-intelligence-data1/raw_data/*",
          "arn:aws:s3:::housing-intelligence-data1/processed_data/*"
        ]
      },
      {
        Effect   = "Allow"
        Action   = ["sts:AssumeRole"]
        Resource = aws_iam_role.databricks_data.arn
      },
      {
        Sid    = "ManagedFileEventsSetup"
        Effect = "Allow"

        Action = [
          "sns:ListSubscriptionsByTopic",
          "sns:GetTopicAttributes",
          "sns:SetTopicAttributes",
          "sns:CreateTopic",
          "sns:TagResource",
          "sns:Publish",
          "sns:Subscribe",

          "sqs:CreateQueue",
          "sqs:DeleteMessage",
          "sqs:ReceiveMessage",
          "sqs:SendMessage",
          "sqs:GetQueueUrl",
          "sqs:GetQueueAttributes",
          "sqs:SetQueueAttributes",
          "sqs:TagQueue",
          "sqs:ChangeMessageVisibility",
          "sqs:PurgeQueue"
        ]

        Resource = [
          "arn:aws:sqs:*:*:csms-*",
          "arn:aws:sns:*:*:csms-*"
        ]
      },

      # List managed File Events resources
      {
        Sid    = "ManagedFileEventsList"
        Effect = "Allow"

        Action = [
          "sqs:ListQueues",
          "sqs:ListQueueTags",
          "sns:ListTopics"
        ]

        Resource = [
          "arn:aws:sqs:*:*:csms-*",
          "arn:aws:sns:*:*:csms-*"
        ]
      },

      # Cleanup managed File Events resources
      {
        Sid    = "ManagedFileEventsTeardown"
        Effect = "Allow"

        Action = [
          "sns:Unsubscribe",
          "sns:DeleteTopic",
          "sqs:DeleteQueue"
        ]

        Resource = [
          "arn:aws:sqs:*:*:csms-*",
          "arn:aws:sns:*:*:csms-*"
        ]
      }
    ]
  })
}

resource "aws_iam_role" "databricks_data" {
  name = "databricks-housing-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          "AWS" : [
            "arn:aws:iam::414351767826:role/unity-catalog-prod-UCMasterRole-14S5ZJVKOTYTL",
            "arn:aws:iam::666386405697:role/databricks-housing-s3-role"
          ]
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.databricks_external_id
          }
        }
      }
    ]
  })
}