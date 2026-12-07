import platform
import sys

print("Python:", sys.version.split()[0])
print("System:", platform.system(), platform.release())
print("Host:", platform.node())
print("Sum 1..100 =", sum(range(1, 101)))
