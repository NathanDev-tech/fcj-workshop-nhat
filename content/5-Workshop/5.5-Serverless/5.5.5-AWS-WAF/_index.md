---
title: "Set Up AWS WAF"
date: 2024-01-01
weight: 5
chapter: false
pre: " <b> 5.5.5. </b> "
---

## Objective

Our team checked how to connect AWS WAF to CloudFront for RakiBookery. First, we needed to find the distribution that served the website. We used the domain in the browser and the `WebACLId` field to check it.

## Where AWS WAF checks requests

The browser sends a request to CloudFront. When a web ACL is attached, AWS WAF checks the request at this step. CloudFront sends allowed requests to the ALB for PHP pages or to Amazon S3 for static files, as shown in [section 5.4.4]({{< relref "/5-Workshop/5.4-Deployment/5.4.4-Cloudfont-and-R53/" >}}).

A CloudFront web ACL uses the `CLOUDFRONT` scope and is managed in N. Virginia (`us-east-1`). For an ALB in Singapore, use a `REGIONAL` web ACL in `ap-southeast-1`. A web ACL attached to CloudFront checks traffic sent through that distribution. [AWS guide to web ACL scopes and associations](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html).

## 1. Check the distribution and the web ACL

On 24 November 2026, we used CloudShell to check two distributions. The result showed that `RakiBookery-Prod-WAF` was a global web ACL. It was attached to the disabled distribution. The enabled distribution that served the website had an empty `WebACLId` at the time of the check.

| Distribution at the time of the check | Enabled | Web ACL |
| --- | --- | --- |
| Disabled CDN distribution | `false` | `RakiBookery-Prod-WAF` |
| Website distribution | `true` | Empty |

To check again, open **CloudFront → Distributions**, match the website domain, and copy the distribution ID. Replace `DISTRIBUTION_ID` below with that ID and run the command in CloudShell. The command only reads the configuration. [AWS CLI reference for get-distribution](https://docs.aws.amazon.com/cli/latest/reference/cloudfront/get-distribution.html).

~~~bash
aws cloudfront get-distribution \
  --id "DISTRIBUTION_ID" \
  --query 'Distribution.{Domain:DomainName,Status:Status,Enabled:DistributionConfig.Enabled,WebACLId:DistributionConfig.WebACLId}' \
  --output json --no-cli-pager
~~~

## 2. Attach the web ACL to the website distribution

1. In AWS WAF, open **Resources & protection packs (web ACLs)** and find `RakiBookery-Prod-WAF` under **Global (CloudFront)**. Check its rules, actions and attached distributions.
2. If the website distribution has no web ACL, open **CloudFront → Distributions → select the distribution → Security**. In **Web Application Firewall (WAF)**, choose **Edit → Enable security protections → Use existing WAF configuration**.
3. Select `RakiBookery-Prod-WAF` and save. Wait for CloudFront to deploy the change, then run the command in Step 1 again. `WebACLId` should show the ARN of the selected web ACL. [AWS guide to using an existing web ACL with CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/WAF-one-click.html).

If you need a new web ACL when rebuilding the workshop, choose **Add protection pack (web ACL)** in AWS WAF and select **Amazon CloudFront distribution** as the resource type. Review the name, rules and default action before saving. [AWS guide to creating a web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-creating.html).

## 3. Check requests after the change

- Open the home page, the book catalog and a static file through the website's CloudFront domain. Compare the HTTP status codes with the results from before the change.
- If request sampling is on, open **AWS WAF → Web ACL → Sampled requests**. Match the time and path to see how WAF recorded the request.
- When adding a new rule, test it in `Count` mode first. Check the requests that match before deciding whether to switch to `Block`. [AWS guide to testing WAF rules and checking requests](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-testing.html).

## Conclusion

The 24 November check confirmed that the web ACL existed and showed which distribution it was attached to. That result did not confirm an association with the website distribution. We can check the association through `WebACLId` and check requests through the correct CloudFront domain.
