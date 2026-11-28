"""A cart, with a block copied below and in checkout.py."""


def add(cart, item, qty):
    if qty <= 0:
        raise ValueError("qty")
    entry = cart.get(item, 0)
    entry += qty
    cart[item] = entry
    log("added", item, qty)
    return cart


def put(cart, item, qty):
    if qty <= 0:
        raise ValueError("qty")
    entry = cart.get(item, 0)
    entry += qty
    cart[item] = entry
    log("added", item, qty)
    return None


def log(*args):
    print(*args)
