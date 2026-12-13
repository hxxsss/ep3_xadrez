from connectors.database_connector import get_connection
from models.query_result import QueryResult
from utils.sql_loader import load_sql

QUERIES = {
    "1": ("Hotel com mais jogos", "queries/q1_hotel_most_games.sql"),
    "2": ("Árbitros de jogos com jogadores do país X", "queries/q2_referees_by_player_country.sql"),
    "3": ("Jogadores que só jogaram no hotel onde estavam hospedados", "queries/q3_players_only_in_lodging_hotel.sql"),
    "4": ("Participantes que foram jogadores e árbitros", "queries/q4_players_and_referees.sql"),
    "5": ("Programação dos jogos por hotel", "queries/q5_game_schedule.sql"),
}


def run_query(option, params=None):
    title, file_name = QUERIES[option]

    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute(load_sql(file_name), params)
            columns = [column.name for column in cursor.description]
            rows = cursor.fetchall()
    finally:
        connection.close()

    return QueryResult(title, columns, rows)


def get_params(option):
    # pede os parâmetros de entrada (X, Y) das consultas que usam
    if option == "2":
        country = input("País dos jogadores (X) [Brasil]: ").strip() or "Brasil"
        return {"pais": country}

    if option == "5":
        hotel = input("Nome do hotel (Y) [Enter = todos]: ").strip()
        return {"hotel": hotel or None}

    return None
