import os


def send_sms(mobile, message):
    mode = os.environ.get("SMS_MODE", "console")
    if mode == "console":
        # Testing only: shows the message on screen, no real SMS is sent
        print("SMS to", mobile, ":", message)
        return
    raise NotImplementedError("Real SMS service is not connected yet")