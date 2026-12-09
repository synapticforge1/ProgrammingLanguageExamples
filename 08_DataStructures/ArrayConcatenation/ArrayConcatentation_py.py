def concatenate_arrays(x, y):
    return x + y

if __name__ == "__main__":
    a_vec = [1, 2, 3, 4, 5]
    b_vec = [6] * 5
    c_vec = concatenate_arrays(a_vec, b_vec)
    print(f"{a_vec} ~ {b_vec} => {c_vec}")


