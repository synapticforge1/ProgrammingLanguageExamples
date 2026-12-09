from urllib.parse import unquote

if __name__=="__main__":
    print(unquote('http%3A%2F%2Ffoo%20bar%2F'))