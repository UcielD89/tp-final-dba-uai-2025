import logging
from datetime import datetime
import os

# Asegura que exista la carpeta de logs
if not os.path.exists('logs'):
    os.makedirs('logs')

log_file = os.path.join("logs", "app.log")

def setup_logger(nombre_archivo_log: str):
    os.makedirs("logs", exist_ok=True)
    log_path = os.path.join("logs", nombre_archivo_log)

    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s - %(levelname)s - %(message)s",
        handlers=[
            logging.FileHandler(log_path),
            logging.StreamHandler()
        ]
    )
    return logging.getLogger(__name__)

