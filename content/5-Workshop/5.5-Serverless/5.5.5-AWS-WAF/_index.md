---
title: "Set Up AWS WAF"
date: 2024-01-01
weight: 5
chapter: false
pre: " <b> 5.5.5. </b> "
---

## Objective

Our team set up AWS WAF for the RakiBookery website on Amazon CloudFront. AWS WAF checks web requests at CloudFront. CloudFront sends allowed requests to the Application Load Balancer (ALB) for PHP pages or to Amazon S3 for static files. The origins are set up in [section 5.4.4]({{< relref "/5-Workshop/5.4-Deployment/5.4.4-Cloudfont-and-R53/" >}}).

## Before you start

In **CloudFront → Distributions**, find `rakibookery-prod-php-edge-cdn`. Check that its ID is `EL1LL96GOXSJG` and its domain is `d3nvhtmwuhmywh.cloudfront.net`. A web ACL for CloudFront uses the **CloudFront (Global)** scope in N. Virginia (`us-east-1`). [AWS guide to web ACL scopes](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html)

## Step 1. Set up the web ACL

1. Open **AWS WAF & Shield → Protection packs (web ACLs) → Create protection pack (web ACL)**.
2. Under **App category**, select **E-commerce & transaction platforms**. For **App focus**, select **Both API and web**, as in our setup.
3. In **Select resources to protect**, choose **Add resources** and select the CloudFront distribution `EL1LL96GOXSJG`.
4. Open **Choose initial protections** and review the rules before continuing. In **Name and describe**, enter `RakiBookery-Prod-WAF` as the name. [AWS guide to setting up a web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-creating.html)

![Web ACL setup with the RakiBookery CloudFront distribution](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/01-create-web-acl.png)

## Step 2. Set the default action and review the rule

In the setup options, set **Default action** to **Allow**. AWS WAF uses this action when no rule has decided to allow or block the request. Review the settings and create the protection pack.

Open `RakiBookery-Prod-WAF` in the list to check **Scope**, **Capacity**, and **Default action**. Our setup shows **CloudFront**, **100 WCU**, and **Allow**. The **Rules** column shows one entry. Open that entry to see the rule name and action before reusing the setup. If you add a new rule, try it in **Count** first and check the matching requests before using **Block**. [AWS guide to testing WAF rules](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-testing.html)

![Web ACL details with CloudFront scope, 100 WCU, and default action Allow](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02-web-acl-details.png)

## Step 3. Check which resource is linked

In the row for `RakiBookery-Prod-WAF`, choose **Manage** under **Resources**. The **Manage resources** panel should list distribution `EL1LL96GOXSJG`. If you started with an existing web ACL and the distribution has no web ACL attached, choose **Add global resources**, select the distribution, and choose **Add**. [AWS guide to linking a web ACL to a resource](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating.html)

We kept the CloudFront request body inspection limit at the default **16 KB**. This setting tells rules how much of the request body AWS WAF can inspect.

![The RakiBookery distribution listed under protected resources with the default 16 KB limit](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/03-linked-cloudfront-resource.png)

## Step 4. Verify the setup in CloudFront

Open distribution `EL1LL96GOXSJG` and select **Security**. In **Web Application Firewall (WAF)**, check for **Enabled** and `RakiBookery-Prod-WAF (WAFv2)`. [AWS guide to using a web ACL with CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/WAF-one-click.html)

![CloudFront Security tab showing RakiBookery-Prod-WAF enabled](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/04-cloudfront-waf-enabled.png)

You can also check the link in CloudShell. After CloudFront finishes deploying, **Status** should be `Deployed` and **WebACLId** should contain the ARN for `RakiBookery-Prod-WAF`. [AWS CLI reference for get-distribution](https://docs.aws.amazon.com/cli/latest/reference/cloudfront/get-distribution.html)

~~~bash
aws cloudfront get-distribution \
  --id EL1LL96GOXSJG \
  --query 'Distribution.{Status:Status,WebACLId:DistributionConfig.WebACLId}' \
  --output json --no-cli-pager
~~~

To test normal traffic, open the home page, search for a book, and try signing in. If sampling is enabled, open **Sampled requests** in AWS WAF to check the action for requests shown there.

## Conclusion

The CloudFront **Security** tab shows that `RakiBookery-Prod-WAF` is enabled for the distribution that serves the website. This confirms that the web ACL is linked. Checking which requests a rule counts or blocks is a separate test.
