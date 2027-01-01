# Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_py/ folder (removed at the end; removal retries because Windows can briefly hold a deleted file), and opens objects.dat with open(..., "wb"/"rb") because filecmp and fileinput are not file openers.
# Object Serialization in Python
# serialization in python is accomplished via the Pickle module.
# Alternatively, one can use the cPickle module if speed is the key,
# everything else in this example remains the same.

import os
import pickle
import shutil
import time

class Entity:
	def __init__(self):
		self.name = "Entity"
	def printName(self):
		print(self.name)

class Person(Entity): #OldMan inherits from Entity
	def __init__(self): #override constructor
		self.name = "Cletus" 

def remove_work(work):
	# Windows can briefly hold a deleted file, so removal retries
	for _ in range(50):
		shutil.rmtree(work, ignore_errors=True)
		if not os.path.exists(work):
			return
		time.sleep(0.02)
	raise OSError("cannot remove " + work)

instance1 = Person()
instance1.printName()

instance2 = Entity()
instance2.printName()

work = os.path.join(os.getcwd(), "work_py")
remove_work(work)
os.makedirs(work)
target = open(work + "/objects.dat", "wb") # open file

#  Serialize
pickle.dump((instance1, instance2), target) # serialize `instance1` and `instance2`to `target`
target.close() # flush file stream
print("Serialized...")

# Unserialize
target = open(work + "/objects.dat", "rb") # load again
# Warning (security): loading a pickle can run any code that is in the file. Only load files that this program wrote itself.
i1, i2 = pickle.load(target)
target.close()
print("Unserialized...")

i1.printName()
i2.printName()
remove_work(work)
