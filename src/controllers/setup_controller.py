from connectors.database_connector import get_connection
from utils.sql_loader import load_sql


def create_database():
    # schema + triggers + dados numa transação só (R3 e R5 são checadas no commit)
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute(load_sql("schema.sql"))
            cursor.execute(load_sql("constraints.sql"))
            cursor.execute(load_sql("seed.sql"))
        connection.commit()
        print("\nBanco criado e populado com sucesso.")
    except Exception as error:
        connection.rollback()
        print(f"\nErro ao criar o banco: {error}")
    finally:
        connection.close()
