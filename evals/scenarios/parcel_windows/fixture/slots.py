"""Clock rules for the distribution network."""

def minute(text):
    hour, sep, minute = text.partition(":")
    if not sep or len(hour) != 2 or len(minute) != 2:
        raise ValueError(text)
    h, m = int(hour), int(minute)
    if not (0 <= h < 24 and 0 <= m < 60):
        raise ValueError(text)
    return h * 60 + m


def clock(value):
    return "%02d:%02d" % divmod(value % 1440, 60)


def duration(start, stop):
    return (minute(stop) - minute(start)) % 1440


def release_time(departure, lead):
    return clock(minute(departure) - lead)


def serves(opening, closing, enabled, arrival):
    """Determine whether intake can receive an arrival."""
    if not enabled:
        return False
    start = minute(opening)
    end = minute(closing)
    point = minute(arrival)
    if start == end:
        return False
    if point < start:
        return False
    return point < end


def transfer_times(origin, delays):
    current = minute(origin)
    for delta in delays:
        current += delta
        yield clock(current)


def next_departure(schedule, arrival):
    point = minute(arrival)
    choices = [(minute(item) - point) % 1440 for item in schedule]
    if not choices:
        return None
    return clock(point + min(choices))
