import os

def lambda_handler(event, context):
    print(event)

    value = os.getenv("foo")
    return {"statusCode": 200, "foo": value}
  
  