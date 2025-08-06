import os
from db.connection import get_connection
from utils.logger import logger
from dotenv import load_dotenv

load_dotenv()

def generar_informe_arca():
    output_file_path = os.getenv("OUTPUT_FILE_PATH")

    try:
        conn = get_connection()
        cursor = conn.cursor()
        logger.info(f"Ejecutando procedimiento almacenado: spu_informe_arca")
        cursor.callproc("spu_informe_arca")
        conn.commit()
        cursor.close()
        conn.close()
        logger.info("Procedimiento ejecutado exitosamente.")

    except Exception as e:
        logger.error(f"Error al ejecutar el procedimiento: {e}")
