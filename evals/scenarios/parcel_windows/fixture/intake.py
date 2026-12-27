from slots import serves

def admit(depot, arrival):
    return serves(*depot, arrival)
