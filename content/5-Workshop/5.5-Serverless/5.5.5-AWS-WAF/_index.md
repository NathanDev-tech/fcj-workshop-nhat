---
title: "Set Up AWS WAF"
date: 2024-01-01
weight: 5
chapter: false
pre: " <b> 5.5.5. </b> "
---

## Objective

Our team set up AWS WAF for the RakiBookery website on Amazon CloudFront. AWS WAF checks web requests at CloudFront. For allowed requests, CloudFront can serve files from its cache. When it needs to contact an origin, it uses the Application Load Balancer (ALB) for PHP pages or Amazon S3 for static files. See how to set up these origins in [section 5.4.4]({{< relref "/5-Workshop/5.4-Deployment/5.4.4-Cloudfont-and-R53/" >}}).

## Before you start

In **CloudFront → Distributions**, find `rakibookery-prod-php-edge-cdn`. Check that its ID is `EL1LL96GOXSJG` and its domain is `d3nvhtmwuhmywh.cloudfront.net`. A web ACL for CloudFront uses the **CloudFront (Global)** scope in N. Virginia (`us-east-1`). [AWS guide to web ACL scopes](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html)

## Step 1. Set up the web ACL

1. Open **AWS WAF & Shield → Protection packs (web ACLs) → Create protection pack (web ACL)**.
2. Under **App category**, select **E-commerce & transaction platforms**. For **App focus**, select **Both API and web**, as in our setup. This choice helps AWS suggest rules. This web ACL checks requests that go through the selected CloudFront distribution.
3. In **Select resources to protect**, choose **Add resources** and select the CloudFront distribution `EL1LL96GOXSJG`.

![Web ACL setup with the RakiBookery CloudFront distribution](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/01-create-web-acl.png)

## Step 2. Add the PHP rule group

In **Choose initial protections**, select **You build it** to add the group used in our setup. In **Add rules**, choose **AWS-managed rule group**, then select `AWSManagedRulesPHPRuleSet` from AWS Managed Rules. The console lists it as `AWS-AWSManagedRulesPHPRuleSet` and shows **100 WCU**. This group checks for request patterns linked to PHP vulnerabilities. If the web ACL already exists, open its **Rules** column to check the group. [AWS guide to adding rules when creating a web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-creating.html) · [AWS PHP managed rule group](https://docs.aws.amazon.com/waf/latest/developerguide/aws-managed-rule-groups-use-case.html#aws-managed-rule-groups-use-case-php-app)

![The PHP managed rule group in RakiBookery-Prod-WAF](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02a-php-managed-rule-group.png)

In the group settings, choose **All requests** under **Inspection** and leave **Override rule group** unchecked. Check each action against the settings shown in our console.

- **Count** for `PHPUploadProgressSerializedObject_BODY` and `PHPFPMSmuggling_BODY`. AWS WAF counts a match and keeps checking the request.
- **Block** for `PHP2Shell_BODY`, `PHP2Shell_BODY_Extended`, and the four `PHPHighRiskMethodsVariables` rules for headers, query string, body, and URI path. AWS WAF blocks a request when one of these rules matches. [AWS guide to rule actions](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-rule-actions.html)

![Inspection and individual PHP rule actions in AWS WAF](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02b-php-rule-actions.png)

In **Name and describe**, enter `RakiBookery-Prod-WAF`. Set **Default action** to **Allow**. AWS WAF uses the default action if it reaches the end of the rule list without an action that stops the check. Review the settings and create the web ACL. Then open its details and check that the scope is **CloudFront**, the capacity is **100 WCU**, and the default action is **Allow**. [AWS guide to the web ACL default action](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-default-action.html)

![Web ACL details with CloudFront scope, 100 WCU, and default action Allow](../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02-web-acl-details.png)

## Step 3. Check which resource is linked

In the row for `RakiBookery-Prod-WAF`, choose **Manage** under **Resources**. The **Manage resources** panel should list distribution `EL1LL96GOXSJG`. If you started with an existing web ACL and the distribution has no web ACL attached, choose **Add global resources**, select the distribution, and choose **Add**. [AWS guide to linking a web ACL to a resource](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating.html)

We kept the CloudFront request body inspection limit at the default **16 KB**. For a rule that checks the request body, CloudFront sends up to the first **16 KB** of the body to AWS WAF. [AWS guide to body inspection limits](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-setting-body-inspection-limit.html)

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
