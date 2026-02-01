
import requests

FAILING_URL = "https://mypkcymxfazidhihriha.supabase.co/storage/v1/object/public/chat-images/41CA9CEB-0011-40DB-9068-AB246B6306B4.jpg"

def check_url():
    print(f"Checking URL: {FAILING_URL}")
    resp = requests.get(FAILING_URL)
    print(f"Status: {resp.status_code}")
    print(f"Headers: {resp.headers}")
    if resp.status_code != 200:
        print(f"Body: {resp.text}")

if __name__ == "__main__":
    check_url()
