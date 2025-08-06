import os
import subprocess
import datetime
from utils.logger import setup_logger
from dotenv import load_dotenv

# Cargar variables del archivo .env
load_dotenv()

# Configuración desde .env
host = os.getenv('DB_HOST')
usuario = os.getenv('DB_USER')
contrasena = os.getenv('DB_PASSWORD')
nombre_bd = os.getenv('DB_NAME')

directorio_backups = os.getenv('BACKUP_DIR')

# Crear carpeta principal de backup si no existe
os.makedirs(directorio_backups, exist_ok=True)

# Fecha y hora del backup
fecha = datetime.datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
ruta_backup_dir = os.path.join(directorio_backups, f'{nombre_bd}_backup_{fecha}')
os.makedirs(ruta_backup_dir, exist_ok=True)

# Logger con archivo ubicado en la misma carpeta del backup
log_file_path = os.path.join(ruta_backup_dir, f"daily_backup_{nombre_bd}_{fecha}.log")
logger = setup_logger(log_file_path)

# Obtener todas las tablas de la base de datos
def obtener_tablas():
    comando = f'mysql -h {host} -u {usuario} -p{contrasena} -e "SHOW TABLES IN {nombre_bd};"'
    resultado = subprocess.run(comando, shell=True, capture_output=True, text=True)
    lineas = resultado.stdout.strip().split('\n')
    return lineas[1:]  # Omitir encabezado

# Exportar cada tabla como archivo .sql
def exportar_tablas():
    tablas = obtener_tablas()
    for tabla in tablas:
        archivo_tabla = os.path.join(ruta_backup_dir, f'{tabla}.sql')
        comando = [
            'mysqldump',
            f'--host={host}',
            f'--user={usuario}',
            f'--password={contrasena}',
            nombre_bd,
            tabla
        ]
        with open(archivo_tabla, 'w') as f:
            subprocess.run(comando, stdout=f)
        logger.info(f'Tabla respaldada: {tabla}')

# Ejecutar backup y sincronizar
if __name__ == '__main__':
    exportar_tablas()
    logger.info(f'🎉 Backup finalizado para base: {nombre_bd}')
    print(f'✅ Backup finalizado: {ruta_backup_dir}')

    # Forzar sincronización con OneDrive
    sincronizar = os.getenv('FORCE_ONEDRIVE_SYNC', 'false').lower() == 'true'
    if sincronizar:
        resultado_sync = subprocess.run(['onedrive', '--synchronize'], capture_output=True, text=True)
        if resultado_sync.returncode == 0:
            logger.info("✅ OneDrive sincronizado correctamente.")
        else:
            logger.error(f"❌ Error al sincronizar OneDrive:\n{resultado_sync.stderr}")
