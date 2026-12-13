from connectors.database_connector import get_connection
from models.restriction_result import RestrictionResult
from utils.sql_loader import load_sql

RESTRICTIONS = {
    "1": ("R1 - Todo jogo tem exatamente dois jogadores", "restriction_tests/r1_two_players.sql"),
    "2": ("R2 - Árbitro não arbitra jogador do mesmo país", "restriction_tests/r2_referee_country.sql"),
    "3": ("R3 - Todo participante participa de pelo menos um jogo", "restriction_tests/r3_participant_without_game.sql"),
    "4": ("R4 - Entradas vendidas não passam da capacidade do salão", "restriction_tests/r4_tickets_capacity.sql"),
    "5": ("R5 - Todo jogo tem pelo menos um movimento", "restriction_tests/r5_game_without_move.sql"),
    "6": ("R6 - Jogador não joga contra si mesmo", "restriction_tests/r6_self_play.sql"),
    "7": ("R7 - Um jogo por sala por dia", "restriction_tests/r7_one_game_per_room_day.sql"),
}


def test_restriction(option):
    # executa uma operação inválida e confere se o banco bloqueia
    title, file_name = RESTRICTIONS[option]

    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute(load_sql(file_name))
        result = RestrictionResult(title, False, "A operação inválida passou!")
    except Exception as error:
        message = str(error).splitlines()[0]
        result = RestrictionResult(title, True, message)
    finally:
        # sempre desfaz, para o teste não alterar os dados
        connection.rollback()
        connection.close()

    return result


def print_restriction_result(result):
    status = "BLOQUEADO (ok)" if result.blocked else "NÃO BLOQUEADO (erro)"
    print(f"\n=== {result.title} ===")
    print(f"{status}: {result.message}")
