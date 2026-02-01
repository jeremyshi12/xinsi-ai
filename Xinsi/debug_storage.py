
import os
from supabase import create_client, Client

# Config from SupabaseManager.swift
SUPABASE_URL = "https://mypkcymxfazidhihriha.supabase.co"
SUPABASE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im15cGtjeW14ZmF6aWRoaWhyaWhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkzMDQ2NjEsImV4cCI6MjA4NDg4MDY2MX0.dpFtKsab2hxk-vJ9HJkqLFBezsMmTUWO4a3-9yyeb8M"

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

BUCKET = "chat-images"

def test_storage():
    print(f"Testing Storage Bucket: {BUCKET}")
    
    # 1. List files
    try:
        print("Listing files...")
        files = supabase.storage.from_(BUCKET).list()
        print(f"Found {len(files)} files.")
        for f in files[:5]:
            print(f" - {f['name']}")
    except Exception as e:
        print(f"List failed: {e}")

    # 2. Upload test file
    test_filename = "test_upload_python.txt"
    try:
        print(f"Uploading {test_filename}...")
        res = supabase.storage.from_(BUCKET).upload(
            file=b"Hello from Python",
            path=test_filename,
            file_options={"content-type": "text/plain", "upsert": "true"}
        )
        print(f"Upload result: {res}")
    except Exception as e:
        print(f"Upload failed: {e}")

    # 3. Get Public URL
    try:
        public_url = supabase.storage.from_(BUCKET).get_public_url(test_filename)
        print(f"Public URL: {public_url}")
        
        # Verify access (using requests if available, or just print it)
        import requests
        resp = requests.get(public_url)
        print(f"Access check: {resp.status_code}")
        if resp.status_code == 200:
            print("✅ File is accessible!")
        else:
            print(f"❌ File is NOT accessible (Status: {resp.status_code})")
            print(resp.text)
    except Exception as e:
        print(f"Public URL check failed: {e}")

if __name__ == "__main__":
    test_storage()
