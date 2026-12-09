import json

if __name__=="__main__":
    data = json.loads('{ "foo": 1, "bar": [10, "apples"] }')
    sample = { "blue": [1,2], "ocean": "water" }
    json_string = json.dumps(sample)    
    print(json_string)
    print(sample)
    print(data)