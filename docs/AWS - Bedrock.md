# Bedrock

This document assumes you, or someone in your department already has an AWS account. The following instructions are for an AWS administrator who has permissions to create new resources in AWS.

This document handles:

- Setting up LLMs
- Deploying Open WebUI as a secure gateway to Bedrock
- If you need HIPAA

This document is meant for people who:

- Do not want to buy and run their own servers
- Want someone else to manage liability for data security

### Do you already have a cloud account?

- **No — I need to set up a cloud provider first:** Go to [Create an AWS Account](https://github.com/TheResilientCollective/Guide-to-LLMs-in-Public-Health/blob/HEAD/docs/AWS%20-%20Create%20Account.md).
- **Yes — I already use Microsoft Azure:** Go to [Azure - Microsoft Foundry](https://github.com/TheResilientCollective/Guide-to-LLMs-in-Public-Health/blob/HEAD/docs/Azure%20-%20Microsoft%20Foundry.md).
- **Yes — I already use Google Cloud Platform (GCP):** Go to [GCP - Vertex AI](https://github.com/TheResilientCollective/Guide-to-LLMs-in-Public-Health/blob/HEAD/docs/GCP%20-%20Vertex%20AI.md).
- **Yes — I already have an AWS account:** Continue with this document.

You do not need to be a programmer to follow this guide, but you will need administrator access to your organization's AWS account.

## What is Bedrock?

There are a bunch of different companies that make different LLMs (for example, Anthropic, Meta, Cohere, AI21, and Amazon itself). AWS Bedrock is a single service that lets you access many of these different models through one AWS account, without signing up separately with each company.

At a high level, you will need to:

1. Enable Bedrock access in AWS
2. Create a Bedrock API key (used by your server to authenticate with Bedrock)
3. Deploy Open WebUI as a secure gateway for your staff to access Bedrock

## 1. Enable Bedrock and Generate Your API Key

### Step 1: Sign in to the AWS Console

Go to **https://console.aws.amazon.com/** and sign in with your organization's AWS administrator credentials.

### Step 2: Open Bedrock and check your AWS region

1. In the AWS Console search bar at the top, type **Bedrock** and select **Amazon Bedrock** from the results.
2. Check the **AWS Region** shown in the top-right corner of the AWS Console (for example, `Oregon (us-west-2)` or `N. Virginia (us-east-1)`). Write down the region code (such as `us-west-2` or `us-east-1`) — you will enter this into the setup script in Section 2.

### Step 3: If you need HIPAA

If your organization handles protected health information (PHI) and needs to comply with HIPAA, complete this section **before** sending any data to Bedrock.

#### Sign a Business Associate Addendum (BAA)

AWS offers a HIPAA-compliant environment, but you must sign a BAA with AWS before using Bedrock with PHI. You can request this through AWS Support or your AWS account representative.

- [AWS HIPAA Compliance](https://aws.amazon.com/compliance/hipaa-compliance/)
- [AWS Business Associate Addendum (BAA)](https://aws.amazon.com/compliance/baa/)

#### Use HIPAA-eligible models and regions

Not every Bedrock model and not every AWS region is HIPAA-eligible. Before sending any health information to a model:

1. Confirm the specific model you plan to use is HIPAA-eligible in Bedrock.
2. Confirm you are running in an AWS region that supports HIPAA for Bedrock.
3. Sign the BAA **before** you send any PHI to the model.

- [AWS Bedrock Security and Compliance](https://docs.aws.amazon.com/bedrock/latest/userguide/security.html)

#### Do not send PHI until the BAA is in place

Until you have signed the BAA and confirmed HIPAA eligibility, treat Bedrock as not suitable for health information. Use de-identified or test data only.

### Step 4: Generate a Bedrock API key

Your Open WebUI server connects to Bedrock using an **Amazon Bedrock API key** that you generate once in the AWS Console. Your staff never see AWS credentials — they just sign in to your Open WebUI website and chat.

1. In the Amazon Bedrock console, go to **API keys** (in the left sidebar under "Settings").
2. Click **Generate long-lived API key**.
3. Set **Expiry** to **Never** (or pick a date you will remember to rotate it).
4. Click **Generate**.
5. **Copy the API key** immediately — it starts with `ABSK` and you won't be able to see it again after you close this screen.
6. Save the key somewhere safe, such as your organization's password manager, and keep it handy for the setup script in the next section.

> ⚠️ Treat this key like a password. Anyone with it can invoke Bedrock models on your AWS account.

### Step 5: Create a knowledge base or agent (optional)

If you want staff to ask questions about your own documents (for example, policy manuals or forms), you can set up a **Bedrock Knowledge Base**. This is optional — you can skip it if you only need staff to chat with a general-purpose model.

---

## 2. Deploy Open WebUI on EC2

Instead of giving every employee API keys or access to the AWS Console, deploy an **Open WebUI** server on an AWS EC2 virtual machine. The setup script below automatically launches Open WebUI alongside a local **LiteLLM** gateway that connects directly to AWS Bedrock's native API, so every Bedrock chat model in your region (including Anthropic Claude, Amazon Nova, OpenAI GPT, Google Gemma, and Meta Llama) appears automatically and works out of the box.

### Step 1: Launch an EC2 instance

Make sure you are still in the same AWS region you noted in Section 1.

- In the AWS Console, go to **EC2** → **Launch Instance**.
- Under **Application and OS Images**
    - Choose **Ubuntu** as the OS.
- Under **Instance Type**
    - Choose **t3.large**.
- Skip **Key Pair (login)**
- Under **Network Settings**
    - Choose **Create security group**
    - Check boxes for **Allow SSH**, **Allow HTTPS**, and **Allow HTTP**
- Under **Configure Storage**
    - Set to **128 GiB**
- Click **Launch Instance**
    - Select **Proceed without key pair** if asked
- You should see a **Success** banner. Click on the link to open the server.
  ![AWS Instance Created.png](./.attachments/AWS Instance Created.png)
- You may need to wait a moment, then click **Connect** in the top right ![724ec8f09f77c9bf485a5bd0ba1b8e5f.png](./.attachments/724ec8f09f77c9bf485a5bd0ba1b8e5f.png)
    - When asked for how to connect, just click **Connect** again.

### Step 2: Run the setup script

You should now have a terminal open in your browser (do you feel like a hacker yet?). Copy and paste this one command into the terminal, then press Enter:

```bash
curl -fsSL https://raw.githubusercontent.com/TheResilientCollective/Guide-to-LLMs-in-Public-Health/HEAD/scripts/aws-openwebui.sh | bash
```

This downloads the setup script and runs it on your server (read it here: [`scripts/aws-openwebui.sh`](https://github.com/TheResilientCollective/Guide-to-LLMs-in-Public-Health/blob/HEAD/scripts/aws-openwebui.sh)). It installs Docker and Caddy, starts Open WebUI together with a local LiteLLM gateway connected to Bedrock (all of your region's models appear automatically), and sets up HTTPS. Only ports 80/443 are exposed; staff never see your Bedrock key.

As soon as the command runs, it asks you three quick questions:

1. **Your AWS Region** (press Enter for `us-west-2`, or type your region code such as `us-east-1`).
2. **Your Bedrock API key** (paste the `ABSK...` key you copied in Section 1).
3. **Whether you own a domain name:**
    - If **yes**: it shows your server's IP so you can create a DNS `A` record, then configures a real HTTPS certificate (Let's Encrypt) automatically.
    - If **no**: it generates a self-signed certificate (your browser will show a warning on first visit — click **Advanced** → **Proceed anyway**).

Installation then runs on its own for 2–3 minutes and ends by printing your Open WebUI HTTPS URL and how many Bedrock models it found.

> 💡 If you made a typo in your API key, region, or domain name, just run the same `curl ... | bash` command again. It replaces the setup cleanly and keeps your staff's accounts and chat history.

---

## 3. Sign In and Start Chatting

Because the setup script pre-connects Open WebUI to Bedrock through the local LiteLLM gateway, **you do not need to configure any API connections inside Open WebUI**.

### Step 1: Create your Open WebUI admin account

1. Open the HTTPS URL printed at the end of the setup script in your web browser.
2. Complete the first-time sign-up screen to create the **admin account**.
3. Create an **admin account that is separate from your personal account** — this admin account is for managing the Open WebUI server, not for daily chatting. Save the admin login credentials (email and password) in your organization's password manager so they are not lost and can be accessed by authorized staff.

### Step 2: Choose a model and start chatting

1. In the chat interface, open the **Select a model** dropdown at the top of the screen.
2. Choose any chat model from the list — for example:
    - **Anthropic Claude** (e.g., `us.anthropic.claude-sonnet-4-6`, `us.anthropic.claude-haiku-4-5-20251001-v1:0`)
    - **OpenAI on Bedrock** (e.g., `us.openai.gpt-6-astra`, `us.openai.gpt-6-sol`)
    - **Google Gemma** (e.g., `google.gemma-3-27b-it`, `google.gemma-3-12b-it`)
    - **Amazon Nova** (e.g., `us.amazon.nova-pro-v1:0`, `us.amazon.nova-2-lite-v1:0`)
    - **Meta Llama** (e.g., `us.meta.llama3-3-70b-instruct-v1:0`)
3. Type a message and start chatting!

### Step 3 (Recommended): Hide non-chat or unapproved models from staff

AWS Bedrock's model catalog includes specialized non-chat models (such as text-embedding models with `embed` in the name, search rerankers with `rerank` in the name, and image generators like `stability` or `nova-canvas`) that appear alphabetically at the top of the list but are not meant for text chat. You may also want to restrict staff to only specific HIPAA-eligible models:

1. Click your profile icon in Open WebUI and open **Admin Panel → Settings → Models**.
2. Toggle off any models you do not want staff to see in their dropdown menu (or hide everything except the 2–3 chat models your department approves).
3. Your staff can now visit your Open WebUI HTTPS URL, create their accounts, and start chatting with your approved Bedrock models.

---

## Costs

Bedrock charges based on:

- **Input tokens** — the text you send to the model (your questions and any documents)
- **Output tokens** — the text the model sends back (its answers)

Different models have different prices. More powerful models generally cost more. You can view current pricing on the AWS Bedrock pricing page, and you should set up a billing alarm in AWS (as described in "Create an AWS Account") so you are notified if spending goes above a monthly limit you choose.

## Next steps

After deploying your Bedrock gateway:

1. If you handle health information, ensure your AWS BAA is signed and restrict Open WebUI (**Admin Panel → Settings → Models**) to HIPAA-eligible models only before sending any PHI.
2. Give staff the Open WebUI HTTPS URL so they can chat with Bedrock models through a browser.
3. Set a monthly spending limit and billing alarm in AWS.
