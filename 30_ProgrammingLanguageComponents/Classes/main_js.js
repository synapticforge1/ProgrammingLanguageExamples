// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class Car {
  /**
   * A few brands of cars
   * @type {string[]}
   */
  static brands = ['Mazda', 'Volvo'];

  weight = 1000;
  brand;
  price;

  /**
   * @param {string} brand - car brand
   * @param {number} weight - mass of car
   */
  constructor(brand, weight) {
    if (brand) this.brand = brand;
    if (weight) this.weight = weight
  }

  /**
   * Formatted stats string
   */
  get formattedStats() {
    let out =
      `Type: ${this.constructor.name.toLowerCase()}`
      + `\nBrand: ${this.brand}`
      + `\nWeight: ${this.weight}`;

    if (this.size) out += `\nSize: ${this.size}`;

    return out
  }
}

class Truck extends Car {
  size;

  constructor(brand, size) {
    super(brand, 2000);
    if (size) this.size = size;
  }
}

let myTruck = new Truck('Volvo', 2);
if (myTruck.formattedStats !== 'Type: truck\nBrand: Volvo\nWeight: 2000\nSize: 2') throw new Error('Truck stats');

// The shared second class: a population counter, a name, a gender and an age.
class MyOtherClass {
  static count = 0;  // Population of MyOtherClass objects

  constructor(name, gender = "Male", age = "-") {
    MyOtherClass.count += 1;
    this.name = name;
    this.gender = gender;
    this.age = age;
  }
}

const person1 = new MyOtherClass("John");
console.log(`Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}`);
console.log();

const person2 = new MyOtherClass("Jane", "Female", "23");
console.log(`Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}`);
