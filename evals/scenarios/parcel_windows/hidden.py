from intake import admit
from slots import duration, next_departure, release_time, transfer_times


def fmt(n):
    return "%02d:%02d" % divmod(n, 60)


for start, stop in [(0, 0), (539, 539), (1350, 255), (1200, 0),
                    (0, 1), (380, 1130), (1439, 1), (0, 1439)]:
    for point in range(1440):
        expected = (point - start) % 1440 < (stop - start) % 1440
        assert admit((fmt(start), fmt(stop), True), fmt(point)) is expected
        assert admit((fmt(start), fmt(stop), False), fmt(point)) is False

for bad in ["24:00", "2:33", "00:60", "oops"]:
    try:
        admit(("23:00", "01:00", True), bad)
    except ValueError:
        pass
    else:
        raise AssertionError(bad)

assert duration("23:00", "01:01") == 121
assert release_time("00:01", 2) == "23:59"
assert list(transfer_times("23:00", [61, 60])) == ["00:01", "01:01"]
assert next_departure(["03:00", "04:00"], "22:00") == "03:00"
