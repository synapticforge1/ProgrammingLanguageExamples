import os
if __name__=="__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    with open(cwd + "/rsc/input.txt", "r") as file:
        for line in file:
            print(line.strip())

