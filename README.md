# Hermes Agent Docker

Ambiente Docker pronto per eseguire **Hermes Agent** con dashboard web, profilo persistente e accesso opzionale al Docker socket dell'host.

Questo repository contiene una configurazione minimale per avviare Hermes dentro un container Python, esponendo la dashboard solo in locale sulla porta `8787`.

## Cosa include

| File | Descrizione |
| --- | --- |
| `Dockerfile` | Costruisce l'immagine basata su `python:3.12-slim`, installa dipendenze di sistema e `hermes-agent[acp]`. |
| `docker-compose.yml` | Definisce il servizio `hermes`, le porte, i volumi e le variabili ambiente. |
| `docker-entrypoint.sh` | Prepara la cartella persistente `/home/hermes/.hermes` e allinea i permessi del Docker socket. |
| `hermes-wrapper.sh` | Wrapper che esegue Hermes come utente non-root quando necessario. |

## Architettura

```text
Host
├── Projects locali  ───────────────► /workspace nel container
├── Docker socket    ───────────────► /var/run/docker.sock nel container
└── Volume Docker hermes_data ──────► /home/hermes/.hermes nel container

Container hermes-agent
├── Python 3.12 slim
├── Hermes Agent installato via pip
├── Dashboard Hermes su 0.0.0.0:8787
└── Profilo persistente in /home/hermes/.hermes
```

## Requisiti

- Docker installato sull'host
- Docker Compose disponibile sull'host
- Accesso alla cartella dei progetti che vuoi montare in `/workspace`

> Nota: nel container viene installato anche il client Docker (`docker.io`) e viene montato `/var/run/docker.sock`, così Hermes può interagire con Docker sull'host quando necessario.

## Configurazione

Nel file `docker-compose.yml` il servizio monta questa cartella host:

```yaml
- /Users/vitomex/Documents/Projects:/workspace
```

Se usi un percorso diverso, modificalo prima di avviare:

```yaml
volumes:
  - hermes_data:/home/hermes/.hermes
  - /percorso/dei/tuoi/progetti:/workspace
  - /var/run/docker.sock:/var/run/docker.sock
```

La dashboard è pubblicata così:

```yaml
ports:
  - '127.0.0.1:8787:8787'
```

Quindi sarà accessibile solo dal computer locale su:

```text
http://127.0.0.1:8787
```

## Avvio rapido

Dalla cartella del progetto:

```bash
docker compose up -d --build
```

Poi apri:

```text
http://127.0.0.1:8787
```

## Log

Per vedere i log del container:

```bash
docker compose logs -f hermes
```

## Entrare nel container

```bash
docker compose exec hermes bash
```

Dentro il container la directory di lavoro predefinita è:

```text
/workspace
```

## Fermare il servizio

```bash
docker compose down
```

## Rimuovere anche i dati persistenti

Attenzione: questo elimina il profilo Hermes salvato nel volume `hermes_data`.

```bash
docker compose down -v
```

## Persistenza dati

Hermes salva configurazioni, profili, skills, memoria e altri dati in:

```text
/home/hermes/.hermes
```

Nel compose questa directory è collegata al volume Docker:

```yaml
volumes:
  hermes_data:
```

Questo significa che i dati sopravvivono al riavvio o alla ricostruzione del container.

## Sicurezza

La dashboard viene avviata con:

```bash
hermes dashboard --host 0.0.0.0 --port 8787 --insecure
```

Nel compose la porta è limitata a `127.0.0.1`, quindi non viene esposta direttamente sulla rete esterna.

Se vuoi pubblicarla su una rete o dietro reverse proxy, valuta di rimuovere `--insecure` e configurare autenticazione/TLS secondo la documentazione ufficiale di Hermes Agent.

Il mount del Docker socket:

```yaml
- /var/run/docker.sock:/var/run/docker.sock
```

permette al container di controllare Docker sull'host. Usalo solo in ambienti fidati.

## Come funziona il Dockerfile

1. Parte da `python:3.12-slim`.
2. Installa strumenti utili: `git`, `curl`, `bash`, `nano`, `openssh-client`, certificati CA e Docker CLI.
3. Crea l'utente `hermes`.
4. Installa Hermes Agent con supporto ACP:

   ```bash
   pip install --user 'hermes-agent[acp]'
   ```

5. Sostituisce il comando `hermes` con un wrapper che richiama `hermes-real` con l'utente corretto.
6. Avvia la dashboard Hermes come comando predefinito.

## Troubleshooting

### `docker compose` non esiste

Su alcune installazioni il plugin moderno `docker compose` potrebbe non essere disponibile. In quel caso prova:

```bash
docker-compose up -d --build
```

oppure installa il plugin Docker Compose ufficiale.

### Permessi sul Docker socket

L'entrypoint legge il gruppo proprietario di `/var/run/docker.sock` e aggiunge l'utente `hermes` a quel gruppo. Questo serve a permettere l'uso del comando `docker` dentro il container senza eseguire Hermes come root.

### Dashboard non raggiungibile

Controlla che il container sia in esecuzione:

```bash
docker compose ps
```

Controlla i log:

```bash
docker compose logs -f hermes
```

Verifica che la porta sia corretta:

```text
http://127.0.0.1:8787
```

## Struttura repository

```text
.
├── Dockerfile
├── README.md
├── docker-compose.yml
├── docker-entrypoint.sh
└── hermes-wrapper.sh
```

## Licenza

Aggiungi qui la licenza del progetto, se vuoi pubblicarlo su GitHub.
