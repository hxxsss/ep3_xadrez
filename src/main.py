from controllers.query_controller import QUERIES, get_params, run_query
from controllers.restriction_controller import RESTRICTIONS, print_restriction_result, test_restriction
from controllers.setup_controller import create_database
from utils.table_printer import print_table


def show_menu():
    print("\nCAMPEONATOS DE XADREZ ====================")
    print("0  - (Re)criar banco com dados de teste")
    for key, (title, _) in QUERIES.items():
        print(f"C{key} - {title}")
    for key, (title, _) in RESTRICTIONS.items():
        print(f"R{key} - Testar {title}")
    print("S  - Sair")


def main():
    while True:
        show_menu()
        option = input("Opção: ").strip().upper()

        if option == "S":
            break
        elif option == "0":
            create_database()
        elif option[:1] == "C" and option[1:] in QUERIES:
            params = get_params(option[1:])
            print_table(run_query(option[1:], params))
        elif option[:1] == "R" and option[1:] in RESTRICTIONS:
            print_restriction_result(test_restriction(option[1:]))
        else:
            print("Opção inválida.")


if __name__ == "__main__":
    main()
