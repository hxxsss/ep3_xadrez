def print_table(result):
    print(f"\n=== {result.title} ===")

    if not result.rows:
        print("(nenhum resultado)")
        return

    # largura de cada coluna = maior valor entre cabeçalho e linhas
    widths = [len(column) for column in result.columns]
    for row in result.rows:
        for i, value in enumerate(row):
            widths[i] = max(widths[i], len(str(value)))

    header = " | ".join(column.ljust(widths[i]) for i, column in enumerate(result.columns))
    print(header)
    print("-" * len(header))
    for row in result.rows:
        print(" | ".join(str(value).ljust(widths[i]) for i, value in enumerate(row)))
    print(f"({len(result.rows)} linha(s))")
