string = input("Input a string: ")

def number_input():
    try:
        number = float(input("Input a number: "))
    except:
        print("Please input a number not a string")
        number_input()

number_input()