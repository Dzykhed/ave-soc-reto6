# Registros CSV de Evidencia Forense y Snapshots AD

Archivos exportados el `23/11/2026` desde `WIN-SRV22-EN` mediante [03_Adquisicion_Forense_SHA256.ps1](../../servicios/windows-ad/scripts/03_Adquisicion_Forense_SHA256.ps1) (los binarios `.mem` y `.evtx` se excluyen de Git en `.gitignore`):

| Archivo | Contenido | Enlace |
| :--- | :--- | :--- |
| **`Cadena_Custodia_SHA256.csv`** | Hashes SHA-256 de `WIN-SRV22-EN_RAM.mem` (`2048 MB`), `.evtx` y snapshots CSV | [Cadena_Custodia_SHA256.csv](Cadena_Custodia_SHA256.csv) |
| **`Domain_Admins_Snapshot.csv`** | Membresía verificada de `Domain Admins` post-erradicación (solo `Administrator`) | [Domain_Admins_Snapshot.csv](Domain_Admins_Snapshot.csv) |
| **`GPOs_Snapshot.csv`** | Inventario y fechas de modificación de las 5 GPOs en `ave.local` | [GPOs_Snapshot.csv](GPOs_Snapshot.csv) |
