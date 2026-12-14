import csv
import runpy

transform = runpy.run_path("subject.py")["transform"]
with open("workload.csv") as data:
    print(sum(transform(word) != expected for word, expected in csv.reader(data)))
