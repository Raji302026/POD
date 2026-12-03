import ipaddress
import itertools
import sys

path = sys.argv[1]
nets = []
for line in open(path):
    line = line.strip()
    if not line or line.startswith("#"):
        continue
    name, cidr = line.split()
    nets.append((name, ipaddress.ip_network(cidr)))

bad = 0
for (n1, a), (n2, b) in itertools.combinations(nets, 2):
    if a.overlaps(b):
        print("OVERLAP:", n1, a, "and", n2, b)
        bad += 1

print("checked", len(nets), "networks,", bad, "overlaps")
sys.exit(1 if bad else 0)
