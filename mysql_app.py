import mysql.connector as mysql
import getpass
from rich import print
from rich.console import Console
from rich.table import Table
from rich.panel import Panel
from rich import box

console = Console()

DB_NAME = "anime_project"


def connect_to_database(user, password):
    db = mysql.connect(
        host="localhost",
        user=user,
        passwd=password
    )

    if db.is_connected():
        curs = db.cursor()
        curs.execute(f"USE {DB_NAME}")
        db.commit()
        return db, curs
    else:
        print("[bold red]Failed to connect to the database.")
        return None, None


def display_menu():
    print("")
    print(Panel(
        " 0) - Quit\n"
        " 1) - Top anime by average user rating (min votes)\n"
        " 2) - Best genres by average rating (min votes)\n"
        " 3) - Ratings distribution (including -1) with percentages\n"
        " 4) - Most active users (ratings count + avg rating)\n"
        " 5) - Most controversial anime (highest stddev)\n"
        " 6) - Hidden gems (high rating, low members)\n",
        title="[bold yellow]Select the query you want to execute"
    ))


def execute_query(curs, query):
    curs.execute(query)
    return curs.fetchall()


def query_1(curs, query_file):
    try:
        min_votes = int(input("\nMinimum number of votes (e.g., 500): "))
    except Exception:
        print("[bold red]Please insert a valid integer for min votes.")
        return

    query = query_file[0].replace(":min_votes", str(min_votes))
    curs.execute(query)
    rows = curs.fetchall()

    if not rows:
        print("[bold red]No results.")
        return

    table = Table(title=f"Top anime by avg rating (min_votes={min_votes})", box=box.ASCII)
    table.add_column("Anime ID", justify="right", no_wrap=True)
    table.add_column("Name", justify="left")
    table.add_column("Votes", justify="right", no_wrap=True)
    table.add_column("Avg rating", justify="right", no_wrap=True)

    for anime_id, name, n_votes, avg_rating in rows:
        table.add_row(str(anime_id), str(name), str(n_votes), str(avg_rating))

    with console.pager():
        console.print(table)


def query_2(curs, query_file):
    try:
        min_votes = int(input("\nMinimum number of votes per genre (e.g., 100000): "))
    except Exception:
        print("[bold red]Please insert a valid integer for min votes.")
        return

    query = query_file[1].replace(":min_votes", str(min_votes))
    curs.execute(query)
    rows = curs.fetchall()

    if not rows:
        print("[bold red]No results.")
        return

    table = Table(title=f"Best genres by avg rating (min_votes={min_votes})", box=box.ASCII)
    table.add_column("Genre", justify="left")
    table.add_column("Votes", justify="right", no_wrap=True)
    table.add_column("Avg rating", justify="right", no_wrap=True)

    for genre_name, n_votes, avg_rating in rows:
        table.add_row(str(genre_name), str(n_votes), str(avg_rating))

    with console.pager():
        console.print(table)


def query_3(curs, query_file):
    query = query_file[2]
    curs.execute(query)
    rows = curs.fetchall()

    if not rows:
        print("[bold red]No results.")
        return

    table = Table(title="Ratings distribution (including -1)", box=box.ASCII)
    table.add_column("Rating value", justify="right", no_wrap=True)
    table.add_column("Count", justify="right", no_wrap=True)
    table.add_column("Percentage", justify="right", no_wrap=True)

    for rating_value, cnt, pct in rows:
        table.add_row(str(rating_value), str(cnt), f"{pct}%")

    with console.pager():
        console.print(table)


def query_4(curs, query_file):
    try:
        min_ratings = int(input("\nMinimum number of total ratings per user (e.g., 5000): "))
    except Exception:
        print("[bold red]Please insert a valid integer.")
        return

    query = query_file[3].replace(":min_ratings", str(min_ratings))
    curs.execute(query)
    rows = curs.fetchall()

    if not rows:
        print("[bold red]No results.")
        return

    table = Table(title=f"Most active users (min_total_ratings={min_ratings})", box=box.ASCII)
    table.add_column("User ID", justify="right", no_wrap=True)
    table.add_column("Total ratings", justify="right", no_wrap=True)
    table.add_column("Real votes (1-10)", justify="right", no_wrap=True)
    table.add_column("Avg real vote", justify="right", no_wrap=True)

    for user_id, total_ratings, real_votes, avg_vote in rows:
        table.add_row(str(user_id), str(total_ratings), str(real_votes), str(avg_vote))

    with console.pager():
        console.print(table)


def query_5(curs, query_file):
    try:
        min_votes = int(input("\nMinimum number of votes per anime (e.g., 1000): "))
    except Exception:
        print("[bold red]Please insert a valid integer.")
        return

    query = query_file[4].replace(":min_votes", str(min_votes))
    curs.execute(query)
    rows = curs.fetchall()

    if not rows:
        print("[bold red]No results.")
        return

    table = Table(title=f"Most controversial anime (min_votes={min_votes})", box=box.ASCII)
    table.add_column("Anime ID", justify="right", no_wrap=True)
    table.add_column("Name", justify="left")
    table.add_column("Votes", justify="right", no_wrap=True)
    table.add_column("Avg rating", justify="right", no_wrap=True)
    table.add_column("Stddev", justify="right", no_wrap=True)

    for anime_id, name, n_votes, avg_rating, stddev in rows:
        table.add_row(str(anime_id), str(name), str(n_votes), str(avg_rating), str(stddev))

    with console.pager():
        console.print(table)


def query_6(curs, query_file):
    try:
        min_votes = int(input("\nMinimum votes per anime (e.g., 300): "))
        max_members = int(input("Maximum members (popularity) (e.g., 50000): "))
    except Exception:
        print("[bold red]Please insert valid integers.")
        return

    query = (query_file[5]
             .replace(":min_votes", str(min_votes))
             .replace(":max_members", str(max_members)))

    curs.execute(query)
    rows = curs.fetchall()

    if not rows:
        print("[bold red]No results.")
        return

    table = Table(title=f"Hidden gems (min_votes={min_votes}, max_members={max_members})", box=box.ASCII)
    table.add_column("Anime ID", justify="right", no_wrap=True)
    table.add_column("Name", justify="left")
    table.add_column("Members", justify="right", no_wrap=True)
    table.add_column("Votes", justify="right", no_wrap=True)
    table.add_column("Avg rating", justify="right", no_wrap=True)

    for anime_id, name, members, n_votes, avg_rating in rows:
        table.add_row(str(anime_id), str(name), str(members), str(n_votes), str(avg_rating))

    with console.pager():
        console.print(table)


def main():
    print(r"""
     █████╗ ███╗   ██╗██╗███╗   ███╗███████╗
    ██╔══██╗████╗  ██║██║████╗ ████║██╔════╝
    ███████║██╔██╗ ██║██║██╔████╔██║█████╗
    ██╔══██║██║╚██╗██║██║██║╚██╔╝██║██╔══╝
    ██║  ██║██║ ╚████║██║██║ ╚═╝ ██║███████╗
    ╚═╝  ╚═╝╚═╝  ╚═══╝╚═╝╚═╝     ╚═╝╚══════╝
    """)

    password = getpass.getpass("Insert password for localhost --> ")
    db, curs = connect_to_database(user="root", password=password)

    if db is None or curs is None:
        return

    with open("queries.sql", "r", encoding="utf-8") as f:
        query_file = f.read().split(";")

    while True:
        display_menu()
        try:
            desired_query = int(input("\nYour choice -> "))

            if desired_query not in range(0, 7):
                print("[bold red]Please insert a valid number")
                continue

            if desired_query == 0:
                break
            elif desired_query == 1:
                query_1(curs, query_file)
            elif desired_query == 2:
                query_2(curs, query_file)
            elif desired_query == 3:
                query_3(curs, query_file)
            elif desired_query == 4:
                query_4(curs, query_file)
            elif desired_query == 5:
                query_5(curs, query_file)
            elif desired_query == 6:
                query_6(curs, query_file)

        except Exception as e:
            print(f"[bold red]Error:[/bold red] {e}")


    db.close()
    console.print("Goodbye 👋", style="bold #96EFFF")


if __name__ == "__main__":
    main()
