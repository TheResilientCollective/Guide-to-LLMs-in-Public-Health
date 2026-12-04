# Create an AWS Account

## Audience

This document handles:

- Creating a new AWS account

This document is meant for people who:

- Do not already use Amazon Web Services (AWS), Microsoft Azure, or Google Cloud Platform (GCP)
- Do not want to buy and run their own servers
- Want someone else to manage liability for data security

You do not need any technical background to follow this guide. You will need an email address, a phone number, and a credit card.

## What is AWS and a Cloud Service Provider?

A **Cloud Service Provider (CSP)** is a company that owns and runs computers (servers) in large data centers around the world. Instead of buying your own server and keeping it in your office, you "rent" access to the CSP's computers over the internet. You pay only for what you use, and the CSP handles the hardware, electricity, internet connection, physical security, and maintenance.

**AWS (Amazon Web Services)** is one of the world's largest cloud service providers. Others include Microsoft Azure and Google Cloud Platform (GCP).

When you create an AWS account:

- AWS manages the physical hardware your workloads run on.
- AWS takes on much of the responsibility for physical and data-center security.
- You are still responsible for how you configure your account, who you give access to, and what data you store in it.

Think of it like renting an apartment: the building owner maintains the locks, the roof, and the plumbing, but you are responsible for who you give a key to and what you do inside your unit.

## Making a new account

### 1. Open the sign-up page

Go to **https://aws.amazon.com/** and click **Create an AWS Account**.

### 2. Enter your email address

Use an email address you check regularly and that belongs to your organization (not a personal Gmail/Yahoo address if you can avoid it). AWS will send a confirmation code to this address.

### 3. Choose an account name

Enter a name for your AWS account, such as your organization's name (for example, "County Health Department"). This is mainly for your own bookkeeping; you can change it later.

### 4. Provide contact information

AWS will ask for:

- Your full name
- A phone number (AWS may call or text you to verify your identity)
- A mailing address

### 5. Add a credit card

AWS requires a credit or debit card even though many services have a free tier. AWS uses this to:

- Verify your identity
- Bill you for any usage that goes beyond the free tier

You will not be charged just for creating the account. Charges happen only when you use resources that cost money.

### 6. Choose a support plan

AWS will offer several support plans, including a **Basic (free)** plan. Select **Basic** unless your organization specifically needs paid support.

### 7. Complete identity verification

AWS may call the phone number you provided and ask you to enter a PIN shown on the screen. Follow the prompts to finish verification. This is done to help prevent scammers from creating accounts.

### 8. Sign in to the AWS Console

Once your account is active, go to **https://console.aws.amazon.com/** and sign in with the email address and password you created. This is the **AWS Management Console**, the website where you create and manage your cloud resources.

## Who you should and shouldn't invite to your AWS organization

Your AWS account is powerful: anyone with access can create servers, delete data, and run up charges on your credit card. Treat it like a bank account.

### Do invite

- One or two trusted people in your organization who will manage the account (for example, an IT coordinator or program director).
- Each person should have their own login credentials rather than sharing yours.

### Do NOT invite

- Staff or volunteers who only need to use an LLM don't need access to the AWS account itself.
- Don't provide access to anyone outside your organization, unless you have a written agreement covering data security and liability.

### Best practice

Create one "admin" user for day-to-day management and keep the original account email/password (the **root user**) in a secure password manager. Use the root user only for critical tasks like changing billing information or closing the account.

## What are resources and how to manage them

Resources are things like servers that run websites, extremely powerful servers that run LLMs, small security elements, databases, and storage buckets.

Creating or deleting a resource is usually free, but **running a resource costs money**. Costs are based on:

- **Usage** — for example, how many people are asking questions to an LLM
- **Time** — for example, how long a server has been running

### How to avoid surprise charges

1. **Turn resources off when you are not using them.** A server left running 24/7 costs far more than one used for a few hours a day.
2. **Set up a billing alarm.** In the AWS Console, go to **Billing** → **Budgets** and create an alert that emails you if spending goes above a monthly limit you choose (for example, $50).
3. **Use the AWS Free Tier.** Many services are free up to a monthly limit for new accounts. Check whether a service is covered before you create it.
4. **Delete resources you no longer need.** If you create a server for a one-time project, delete it when the project ends rather than leaving it running.

### Where to find your resources

In the AWS Console, use the search bar at the top to find a service (for example, "EC2" for virtual servers, or "S3" for file storage). Each service has its own page where you can create, view, and delete resources.
