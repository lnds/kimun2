def checkout(cart, item, qty):
    # The same steps as cart.add, indented differently.
    if qty <= 0:
            raise ValueError("qty")
    entry = cart.get(item, 0)
    entry += qty
    cart[item] = entry
    log("added", item, qty)
    return cart
