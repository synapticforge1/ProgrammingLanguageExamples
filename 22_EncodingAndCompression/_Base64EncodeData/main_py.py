import urllib.request
import base64

def main():
    url = "http://rosettacode.org/favicon.ico"
    # Add a User-Agent header to mimic a browser
    headers = {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}
    
    try:
        req = urllib.request.Request(url, headers=headers)
        with urllib.request.urlopen(req) as response:
            data = response.read()
            out_base64 = base64.b64encode(data).decode('utf-8')
            print(out_base64)
            
    except Exception as e:
        print(f"An error occurred: {e}")

if __name__ == "__main__":
    main()