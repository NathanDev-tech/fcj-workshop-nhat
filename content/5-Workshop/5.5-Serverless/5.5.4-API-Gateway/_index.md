---
title: "Setup API Gateway"
date: 2024-01-01
weight: 4
chapter: false
pre: " <b> 5.5.4. </b> "
aliases:
  - "/5-workshop/5.5-operations/5.5.4-api-gateway/"
---

## Objective

After the local Lambda handler tests in section 5.5.3, our team needs an HTTPS address for the RakiBookery website to send user questions to the book assistant and to deliver order status notifications to the admin. API Gateway receives the request from the website, forwards the JSON body to Lambda, and returns the result to the interface. This allows the team to test the API call path independently before trying it in a browser.

The system uses two **HTTP APIs** on API Gateway:
- **Chatbot API Gateway:** receives questions from the interface and forwards them to the AI chatbot Lambda (integrated with Bedrock).
- **SNS API Gateway:** receives notification requests and forwards them to the SNS-handling Lambda.

Separating them into two APIs enables independent control over CORS, rate limiting, logging, and access permissions for each function.

## Request Flow

### AI Chatbot Flow

```text
RakiBookery website → HTTP API (Chatbot) → AI Chatbot Lambda → Bedrock + Knowledge Base
RakiBookery website ← HTTP response from API Gateway ← Lambda result
```

### SNS Notification Flow

```text
RakiBookery website → HTTP API (SNS) → SNS Lambda → Amazon SNS
RakiBookery website ← HTTP response from API Gateway ← Lambda result
```

## Test Inputs and Access

Prepare:
- The AI chatbot Lambda function integrated with Bedrock.
- The SNS notification Lambda function.
- The RakiBookery website origin (typically the CloudFront domain).
- A sample question and a sample notification payload.

CORS is configured separately for each API to allow only the website's origin. Routes that require protection can have an authorizer attached. During the testing phase, routes are open but rate limiting (throttling) is still set appropriately.

## Step 1. Create the HTTP API and Connect Lambda

In the Singapore Region (`ap-southeast-1`), open **API Gateway → Create API → HTTP API**.

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-014636.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-014734.png)

Select the **Lambda** integration and choose the appropriate function (e.g., the assistant function configured in [section 5.5.3]({{< relref "/5-Workshop/5.5-Serverless/5.5.3-Bedrock-Demo/" >}})). For the Lambda proxy integration, select payload format **2.0**. The handler reads the HTTP method from `requestContext.http.method` and parses the JSON in the `body` field. Check the function's resource-based policy to confirm that API Gateway has `lambda:InvokeFunction` permission for the correct Lambda function. [AWS guide to Lambda proxy integration](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-develop-integrations-lambda.html).

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015125.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015134.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015203.png)

## Step 2. Set Up the Route and Stage

Use `POST /chat` as the example route and connect it to the Lambda integration created above. In **Stages**, verify which stage is receiving requests and whether **Auto-deploy** is enabled. For the `$default` stage, append `/chat` directly to the invoke URL. For a named stage, copy the URL from the Console and add the route path. Cross-check this final URL with the API call configuration on the website. [AWS guide to HTTP API stages](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-stages.html).

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015233.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015638.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015644.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015922.png)

## Step 3. Configure CORS for Both APIs

If the website and the API use different origins, set **Allow origins** to the website's current origin. For example, the HTTPS address users open through CloudFront. Allow the `POST` method and the `Content-Type` header so the browser can send JSON. If the application sends a token, also allow the `Authorization` header and verify the authorizer matches the project's authentication mechanism. When CORS is enabled on an HTTP API, API Gateway handles the `OPTIONS` preflight and returns the CORS headers as configured on the API. [AWS guide to CORS for HTTP APIs](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-cors.html).

For the first test, use the invoke URL from **Stages** and the actual route path. If access logging is enabled for the stage, configure the log to include the API Gateway request ID, route, and status code. The `request_id` field in the response body comes from Lambda and is used to look up the function log. [AWS HTTP API access logging](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-logging.html).

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015203.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-025813.png)

## Step 4. Configure Throttling

Because RakiBookery is a small-scale demo project (ECS Fargate running 1 task, Lambda at 128–256 MB), rate limits should be set to prevent unexpected costs and protect Lambda from being invoked excessively during testing.

API Gateway HTTP APIs support throttling at two levels:
- **Stage-level:** limits the total traffic entering the stage.
- **Route-level:** limits a specific route individually (takes precedence over stage-level when both are set).

### 4.1. Configure Stage-Level Throttling

Open **API Gateway → select the API → Stages → $default → Edit**.

Set the following values:

| Parameter | Recommended Value | Explanation |
| :--- | :--- | :--- |
| **Rate (req/s)** | `10` | Maximum 10 requests per second across the entire stage |
| **Burst** | `20` | Allows up to 20 concurrent requests instantaneously |

For a demo project, 10 req/s is sufficient for manual testing and demos. A burst of 20 is enough to absorb small spikes from page loads or back-to-back Postman requests.

![Throttling Stage](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-034931.png)

Click **Save** to apply. When the threshold is exceeded, API Gateway automatically returns `429 Too Many Requests` without invoking Lambda.

### 4.2. Verify Throttling Is Working

Use Postman Runner or a curl loop to fire multiple requests in rapid succession:

```bash
for i in $(seq 1 25); do
  curl -s -o /dev/null -w "%{http_code}\n" \
    -X POST <invoke-url>/chat \
    -H "Content-Type: application/json" \
    -d '{"prompt": "test"}' &
done
wait
```

Once the burst limit is exceeded, some requests will return `429`. This is the expected behavior, it confirms throttling is active.

---

## Step 5. Integrate the APIs into the website

The RakiBookery website is a PHP application that reads the addresses of both APIs from the environment variables `AI_API_URL` (chatbot) and `NOTIFY_API_URL` (SNS notifications). The two APIs are integrated in different ways:

| API | Caller | Related files | CORS needed? |
| :--- | :--- | :--- | :--- |
| AI Chatbot | The browser calls API Gateway directly (production) | `app/views/client/head.php`, `public/assets/client/js/chat-bubble.js` | Yes (configured in Step 3) |
| SNS notifications | The PHP server calls API Gateway | `app/services/SnsService.php` | No |

### 5.1. Declare the environment variables

Copy the Invoke URL of each API (**API Gateway → select the API → Stages**), append the route path, and put the values in the `.env` file at the project root:

```dotenv
# Chatbot API (API Gateway → Lambda → Bedrock)
AI_API_URL=https://<chatbot-api-id>.execute-api.ap-southeast-1.amazonaws.com/chat

# Notification API (API Gateway → Lambda → SNS)
NOTIFY_API_URL=https://<sns-api-id>.execute-api.ap-southeast-1.amazonaws.com/notify
```

If you use a named stage (for example `dev`), the URL includes the stage name, such as `.../dev/chat`. With the `$default` stage, there is no stage name in the path.

`public/index.php` loads the `.env` file with `loadEnv()`. This function only sets variables that do not already exist, so **system environment variables take precedence over `.env`**. When running on ECS Fargate, you therefore declare `AI_API_URL` and `NOTIFY_API_URL` in the container's **Environment** section of the Task Definition, and you do not need to bake a `.env` file into the image.

> Do not commit `.env` to GitHub. Commit only `.env.example`.

### 5.2. Integrate the Chatbot API

**a) The page receives the API address.** In `head.php`, PHP passes the address to JavaScript through `window.RAKI_CHAT_API`:

```php
window.RAKI_CHAT_API = <?php echo json_encode(
    env('APP_ENV', 'production') === 'local'
        ? '/api/chat'
        : env('AI_API_URL', '')
); ?>;
```

This gives the website two modes:
- **Production** (`APP_ENV` is not `local`): the browser calls `AI_API_URL` directly, so the CORS configuration from Step 3 must allow the exact origin of the website (the CloudFront domain).
- **Local** (`APP_ENV=local`): the browser calls `/api/chat` on the PHP server itself. The proxy route in `routes/routes.php` receives the request and forwards it to `AI_API_URL` with cURL. This avoids CORS errors during development on `localhost`.

**b) The chat widget sends the question.** `chat-bubble.js` reads `window.RAKI_CHAT_API` and sends a `POST` request with a JSON body:

```js
const payload = {
    prompt: message,
    history: conversationHistory.slice(-10) // up to the 10 most recent turns
};

const response = await fetch(API_ENDPOINT, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
});
```

The widget reads the reply from the `answer` field of the response (it also accepts `reply`, `message` and `text`), so it matches the `{ "answer": "...", "request_id": "..." }` format returned by the chatbot Lambda in the old Step 5.1.

Notes:
- Besides `prompt`, the website also sends `history` so the chatbot can keep context. Check that the chatbot Lambda handler reads or ignores this field without returning an error.
- In `chat-bubble.js`, the `API_ENDPOINT` constant has a hard-coded fallback URL (`.../dev/chat`). When `AI_API_URL` is empty, the widget silently calls that old API. It is better to remove this fallback so a configuration error shows up clearly.
- To run locally, add `APP_ENV=local` to `.env`. This variable is not yet in `.env.example`.

### 5.3. Integrate the SNS notification API

The `SnsService` class (`app/services/SnsService.php`) reads `NOTIFY_API_URL` and sends a JSON `POST` of `{ "subject": "...", "message": "..." }` using cURL (5-second timeout). This is exactly the payload the SNS Lambda handles in section 5.5.3. If `NOTIFY_API_URL` is empty, the class skips sending so the application does not break. If the call fails, it only writes to `error_log`.

The website calls `SnsService` in three places:

| Event | File | Call |
| :--- | :--- | :--- |
| PayPal payment succeeds | `PayPalController.php` | `notifyNewOrder($orderId, $total, 'PayPal')` |
| COD order placed | `OrderController.php` | `notifyNewOrder($orderId, $total, 'COD')` |
| Admin changes order status | `OrderController.php` | `notifyStatusChanged($orderId, $status)` |

Example in `OrderController`:

```php
// Send an SNS notification to the admin
$this->snsService->notifyNewOrder($orderId, $totalAmount, 'COD');
```

Note: `SnsService` treats any status code other than `200` as a failure and logs it. The SNS Lambda must therefore return HTTP `200` on success, as verified with Postman in Step 6.2.

### 5.4. Redeploy and review the configuration

Rebuild the image and deploy the new version (on ECS: update the Task Definition and choose **Force new deployment**) so the application picks up the new environment variables.

Before moving on to testing, double-check the following:
- **Allow origins** (Step 3) matches the website address exactly, including the protocol and domain, with no trailing `/`.
- `AI_API_URL` and `NOTIFY_API_URL` use the correct routes (`/chat`, `/notify`) and the correct stage name.
- Use **View Source** on the page to confirm that `window.RAKI_CHAT_API` prints the correct API address.

---

## Step 6. Test from API to Browser

### 6.1. Test the Chatbot API

Send a `POST` request to the `/chat` route with the following body:

```json
{
  "prompt": "Thông tin nhà sách."
}
```

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-020024.png)

- **Valid question.** Check the HTTP status code and JSON response body. When the handler successfully retrieves the information and generates a response, it should return `200` with an `answer` field and a `request_id`. For this question, compare the answer against the document in the Knowledge Base.

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-020034.png)

- **Test with Postman.** Open Postman and create a `POST` request to the API Gateway Invoke URL (with the route path, e.g. `/chat`). Set the `Content-Type: application/json` header and a JSON body containing a sample question. Send the request and verify the HTTP status code, JSON response body, and `request_id` field. Use the `request_id` to look up the Lambda function log as described in [section 5.6.5]({{< relref "/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/" >}}).

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-postman-023430.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-postman-023441.png)

- **Test on the website.** Open the browser's **Network** panel and send a question from the interface. Verify the URL, method, HTTP status code, and the displayed content. Use the `request_id` in the response to cross-reference the Lambda log as described in [section 5.6.5]({{< relref "/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/" >}}).

After testing with an API client, send the same question from the browser. Compare the JSON response with the answer displayed on the interface to validate the full path from the website to Lambda.

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-web-030419.png)

### 6.2. Test the SNS API

1. Open **Postman** and create a new request with the `POST` method.
2. Paste the **Invoke URL** of the SNS API Gateway plus the route path (e.g. `https://612gc3jaoe.execute-api.ap-southeast-1.amazonaws.com/notify`).
3. In the **Headers** tab, add:
   - Key: `Content-Type`
   - Value: `application/json`

In the **Body** tab, select **raw → JSON** and enter a sample payload (adjust to match the team's handler), for example:

```json
{
  "message": "Đơn hàng mới vừa được tạo",
  "subject": "Thông báo RakiBookery"
}
```

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/sns-api-postman-032438.png)

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/sns-api-postman-032442.png)

Result:

![Chatbot API](../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/sns-api-postman-032514.png)

## Conclusion

The system uses two separate HTTP APIs on API Gateway:
- One API serves the AI chatbot (integrated with Bedrock).
- One API serves the notification function via SNS.

Each API is independently configured for its route, CORS, stage, throttling, and logging, allowing the RakiBookery website to call both serverless services in a clear, maintainable, and testable manner. Separating the APIs also makes it easier to scale or apply different security policies to each function in the future.
