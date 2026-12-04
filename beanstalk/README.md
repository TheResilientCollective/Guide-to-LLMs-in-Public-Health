# Setting up Open WebUI on AWS Beanstalk

## Prerequisites

- An AWS account with access to Elastic Beanstalk, ACM, and Bedrock.
- A zip file containing `docker-compose.yml` and `Dockerrun.aws.json` at the root (provided separately).

## Files to include in the ZIP

Download **[AWS Upload.zip](AWS%20Upload.zip)** — it contains `docker-compose.yml` and `Dockerrun.aws.json` at the root. Upload this ZIP when creating the Beanstalk environment.

---

## Step 1 — Create the application

1. **Elastic Beanstalk → Create application**
    - Application name: `open-webui`

## Step 2 — Create the IAM role

Create **one** IAM role that both the Beanstalk service and the EC2 instances will use. Select this same role for both the **Service Role** and the **EC2 instance profile** during environment creation.

1. **IAM → Roles → Create role**
    - Trusted entity: **AWS service**
    - Use case: **EC2**

2. **Add permissions** — choose one of the following:

    **Option 1 — Attach managed policies (simplest):** Search for and check these policies:
    - `AWSElasticBeanstalkService`
    - `AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy`
    - `AWSElasticBeanstalkWebTier`
    - `AWSElasticBeanstalkWorkerTier`
    - `AWSElasticBeanstalkMulticontainerDocker`
    - `AmazonBedrockFullAccess` (or a tighter custom policy with only the Bedrock actions you need)

    **Option 2 — Single inline policy (copy-paste):** Click **Create inline policy**, switch to the **JSON** tab, and paste:

    ```json
    {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Action": [
                    "elasticbeanstalk:*",
                    "ec2:Describe*",
                    "ec2:RunInstances",
                    "ec2:TerminateInstances",
                    "ec2:StartInstances",
                    "ec2:StopInstances",
                    "ec2:ModifyInstanceAttribute",
                    "ec2:AssociateAddress",
                    "ec2:DisassociateAddress",
                    "cloudwatch:*",
                    "autoscaling:*",
                    "elasticloadbalancing:*",
                    "cloudformation:*",
                    "s3:*",
                    "sqs:*",
                    "sns:*",
                    "iam:GetRole",
                    "iam:ListRoles",
                    "iam:CreateServiceLinkedRole",
                    "bedrock:*"
                ],
                "Resource": "*"
            },
            {
                "Effect": "Allow",
                "Action": "iam:PassRole",
                "Resource": "*",
                "Condition": {
                    "StringEquals": {
                        "iam:PassedToService": [
                            "elasticbeanstalk.amazonaws.com",
                            "ec2.amazonaws.com"
                        ]
                    }
                }
            }
        ]
    }
    ```

3. **Name, review, and create:**
    - Role name: `open-webui-beanstalk-role`
    - Review and click **Create role**.

4. **Edit the trust relationship** so both Elastic Beanstalk and EC2 can assume it:
    - In the IAM console, go to the role → **Trust relationships** tab → **Edit trust policy**
    - Replace the policy with:

    ```json
    {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Principal": {
                    "Service": [
                        "elasticbeanstalk.amazonaws.com",
                        "ec2.amazonaws.com"
                    ]
                },
                "Action": "sts:AssumeRole"
            }
        ]
    }
    ```

---

## Step 3 — Create the environment

> ⚠️ **Critical:** You must select **ECS** as the platform branch (under the Docker platform). Regular Docker only supports `Dockerrun.aws.json` version 1, but your file uses version 2. If you select the wrong branch, deployment will fail with *"unsupported version"*.

1. **Create environment**
    - **Deployment mode:** **Standard**
    - Environment tier: **Web server environment**
    - Platform: **Docker**
    - Platform branch: **ECS** (not regular Docker)
    - Application code: **Upload your code** → select `AWS Upload.zip`
    - **Environment type:** **Load balanced** (required for HTTPS/ALB)

2. **Infrastructure – optional:**
    - Instance type: select **t3.medium**; delete any other instance sizes listed so only t3.medium remains.
    - Root volume: **Volume type: General Purpose (SSD)**, **Size: 50 GiB**

3. **Environment Details > Service Access – optional:**
    - **Service Role:** choose `open-webui-beanstalk-role`.
    - **EC2 instance profile:** choose `open-webui-beanstalk-role` (the **same role** as above).
    - Because the role's trust policy includes both `elasticbeanstalk.amazonaws.com` and `ec2.amazonaws.com`, using the same role for both will work correctly.

4. **Networking / VPC:** leave as-is — VPCs are automatically configured by Beanstalk. Do not manually select VPC/subnets unless you have a specific requirement.

5. Launch the environment and wait for it to turn green (healthy).

## Step 4 — Configure the load balancer for HTTPS

1. Go to **Configuration → Load balancer → Listeners**:
    - Add listener: port **443**, protocol **HTTPS**, default action = forward to the default target group.
    - Add listener: port **80**, protocol **HTTP**, default action = **redirect to 443** (forces HTTPS).
    - For the SSL certificate, choose a certificate from **AWS Certificate Manager** (request it in `us-east-1`) and associate it with the environment's default Beanstalk hostname (e.g. `<env-name>.us-east-1.elasticbeanstalk.com`).
2. **Security groups:**
    - ALB security group: inbound **443** from your staff's IP range (or `0.0.0.0/0` if needed).
    - Instance security group: inbound **80** from the ALB security group only (not open to the internet).
3. Save and wait for the environment to remain healthy.

## Step 5 — Set environment variables

**Configuration → Software → Environment properties**, add:

| Key                  | Value                                                                                                       |
| -------------------- | ----------------------------------------------------------------------------------------------------------- |
| `WEBUI_SECRET_KEY`   | a strong random base64 string — generate one at https://envtools.dev/openssl-rand-generator and paste it in |
| `WEBUI_URL`          | `https://<your-beanstalk-environment-url>`                                                                  |
| `DATA_DIR`           | `/app/backend/data`                                                                                         |
| `AWS_DEFAULT_REGION` | `us-east-1`                                                                                                 |
| `PORT`               | `8080`                                                                                                      |

Apply changes. Beanstalk will redeploy and inject these into the container.

## Step 6 — Test

1. Open the environment URL — it should load over **HTTPS**.
2. Log in as admin, go to **Admin Panel → Connections / Model Providers**, add your Bedrock endpoint, and enable your models.
3. Because the EC2 instance profile has Bedrock permissions, Open WebUI authenticates to Bedrock via AWS service-to-service auth — no access keys in environment variables.

## Step 7 — Production storage (optional)

The named volume `open-webui:/app/backend/data` lives on the instance's root EBS volume and is wiped if Beanstalk replaces the instance. For durable storage, attach **Amazon EFS** and mount it at `/app/backend/data`.

## Troubleshooting

**"Unable to assume role"** — This means the IAM role's trust policy doesn't allow both Elastic Beanstalk and EC2 to assume it. Make sure Step 2 was followed: edit the trust relationship to include both `elasticbeanstalk.amazonaws.com` and `ec2.amazonaws.com` in the `Principal.Service` list.

**"Dockerrun.aws.json specifies an unsupported version"** — You created the environment on the regular **Docker** platform branch instead of **ECS**. You must **terminate this environment** and create a new one, selecting **ECS** as the platform branch. You cannot change the platform branch after environment creation.

**"Service role is missing permissions required to check for managed updates"** — Attach `AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy` to the Service Role.
