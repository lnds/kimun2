# Measured by its indentation, which needs no grammar.


def report(orders, limit):
    lines = []
    for order in orders:
        if order.total > limit:
            lines.append(order.name.ljust(40,
                                          "."))
        else:
            lines.append(order.name)
    return "\n".join(lines)
