
from flask import Flask
import subprocess

app = Flask(__name__)


@app.route("/uptime", methods=['GET'])
def uptime() -> str:
    try:
        # uptime -p возвращает только время работы системы (Linux)
        result = subprocess.run(['uptime', '-p'],
                              capture_output=True,
                              text=True,
                              check=True)
        uptime_str = result.stdout.strip()
        return f"Current uptime is {uptime_str}", 200
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "Uptime command failed", 500


if __name__ == '__main__':
    app.run(debug=True)



from flask import Flask, request
import subprocess
import shlex

app = Flask(__name__)


@app.route("/ps", methods=["GET"])
def ps() -> str:
    # Получаем список аргументов arg из query string
    args = request.args.getlist('arg')

    if not args:
        return '<pre>No arguments provided</pre>', 400

    # Безопасно экранируем каждый аргумент
    safe_args = [shlex.quote(arg) for arg in args]

    # Формируем команду: ['ps', 'a', 'u', 'x']
    command = ['ps'] + args

    try:
        result = subprocess.run(
            command,
            capture_output=True,
            text=True,
            timeout=10
        )

        output = result.stdout if result.stdout else result.stderr
        return f'<pre>{output}</pre>'

    except subprocess.TimeoutExpired:
        return '<pre>Command timeout</pre>', 500
    except Exception:
        return '<pre>Command failed</pre>', 500

if __name__ == "__main__":
    app.run(debug=True)



if __name__ == "__main__":
    app.run(debug=True)
