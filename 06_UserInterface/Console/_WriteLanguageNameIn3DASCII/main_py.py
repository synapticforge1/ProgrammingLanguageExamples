# /// script
# dependencies = [
#     "beautifulsoup4",
#     "requests",
# ]
# ///
import requests # type: ignore
from bs4 import BeautifulSoup # type: ignore

def main():
    text = "Python"
    font = "larry3d"
    url = f"http://www.network-science.de/ascii/ascii.php?TEXT={text}&FONT={font}&RICH=no&FORM=left&WIDT=1000"

    try:
        # Fetch the content
        response = requests.get(url)
        response.raise_for_status() # Raise an error for bad status codes
        
        html_content = response.text

        # Define markers for parsing
        pre_ascii = "<TD><PRE>"
        post_ascii = "\n</PRE>"

        # Find and extract the substring
        if pre_ascii in html_content:
            # Start after the <TD><PRE> tag
            start_index = html_content.find(pre_ascii) + len(pre_ascii)
            # Find the end tag relative to the start
            end_index = html_content.find(post_ascii, start_index)
            
            raw_ascii = html_content[start_index:end_index]

            # Use BeautifulSoup to decode HTML entities (e.g., &gt; to >)
            # 'html.parser' is built-in; 'get_text()' handles the decoding
            decoded_ascii = BeautifulSoup(raw_ascii, "html.parser").get_text()

            print(decoded_ascii)
        else:
            print("Could not find the ASCII container in the response.")

    except requests.exceptions.RequestException as e:
        print(f"Error fetching ASCII art: {e}")

if __name__ == "__main__":
    main()
