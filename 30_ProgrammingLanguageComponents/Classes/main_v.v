// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// In this example, the can_register method has a receiver of type 'User' named 'u'.

struct User {
	age int
}

// 'can_register' is a method of the 'User' struct above

fn (u User) can_register() bool {
	return u.age > 16
}

// The shared second class: a name, a gender and an age.
struct MyOtherClass {
	name   string
	gender string
	age    string
}

// V has no constructors: a factory function does the job, with the defaults.
fn MyOtherClass.new(name string, gender string, age string) MyOtherClass {
	return MyOtherClass{
		name: name
		gender: if gender == '' { 'Male' } else { gender }
		age: if age == '' { '-' } else { age }
	}
}

fn main() {
	user := User{
		age: 10
	}
	user2 := User{
		age: 20
	}
	assert !user.can_register() && user2.can_register()

	person1 := MyOtherClass.new('John', '', '')
	println('Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}')
	println('')

	person2 := MyOtherClass.new('Jane', 'Female', '23')
	println('Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}')
}
