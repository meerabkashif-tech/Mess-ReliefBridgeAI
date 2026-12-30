
import json
import os
from urllib.request import Request, urlopen
from urllib.error import HTTPError, URLError


def send_sms(mobile, message):
    mode = os.environ.get("SMS_MODE", "console").lower()

    if mode == "console":
        print("SMS to", mobile, ":", message)
        return

    if mode != "textbee":
        raise ValueError("Unsupported SMS mode")

    api_key = os.environ.get("TEXTBEE_API_KEY")
    device_id = os.environ.get("TEXTBEE_DEVICE_ID")
    base_url = os.environ.get(
        "TEXTBEE_BASE_URL",
        "https://api.textbee.dev/api/v1"
    ).rstrip("/")

    if not api_key or not device_id:
        raise RuntimeError("TextBee configuration is missing")

    # Convert Pakistani mobile number to international format
    mobile = mobile.strip()

    if mobile.startswith("03") and len(mobile) == 11:
        mobile = "+92" + mobile[1:]
    elif mobile.startswith("92") and len(mobile) == 12:
        mobile = "+" + mobile
    elif not mobile.startswith("+"):
        raise ValueError("Invalid Pakistani mobile number")

    payload = {
        "recipients": [mobile],
        "message": message,
        "deviceId": device_id
    }

    request = Request(
        f"{base_url}/gateway/send-sms",
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "x-api-key": api_key
        },
        method="POST"
    )

    try:
        with urlopen(request, timeout=20) as response:
            result = json.loads(response.read().decode("utf-8"))
            print("TextBee SMS request accepted.")
            return result
    except (HTTPError, URLError, TimeoutError) as error:
        print("TextBee SMS request failed:", type(error).__name__)
        raise RuntimeError("SMS delivery request failed") from error
