# Cypress Test Generator

Ein Tool, das aus einer `tests.json` Datei ausführbare Cypress-Tests generiert. Alles läuft in Docker - kein npm/node/php auf dem Host erforderlich.

## Voraussetzungen

- Docker
- Docker Compose
- Make (optional, aber empfohlen)

## Schnellstart

```bash
# Tests generieren und ausführen
make run

# Oder einzeln:
make generate   # Tests aus tests.json generieren
make test       # Cypress Tests ausführen
```

## Projektstruktur

```
/cycreate
├── tests.json                    # Test-Definitionen (manuell bearbeiten)
├── generate-tests.php            # PHP-Script zum Generieren
├── docker-compose.yml            # Docker Setup
├── cypress.config.js             # Cypress Konfiguration
├── package.json                  # Node Dependencies
├── Makefile                      # Einfache Befehle
└── cypress/
    ├── e2e/
    │   └── generated/            # Generierte Tests (nicht bearbeiten)
    └── support/
        └── e2e.js                # Cypress Support File
```

## JSON Schema

Die `tests.json` Datei definiert alle Tests in einem einfachen Format:

```json
{
  "suites": [
    {
      "name": "Suite Name",
      "tests": [
        {
          "name": "Test Name",
          "steps": [
            { "action": "visit", "url": "https://example.com/" },
            { "action": "expectStatus", "code": 200 },
            { "action": "exists", "selector": ".my-element" },
            { "action": "containsText", "selector": "h1", "text": "Willkommen" }
          ]
        }
      ]
    }
  ]
}
```

### Unterstützte Actions

| Action | Parameter | Beschreibung |
|--------|-----------|--------------|
| `visit` | `url` | URL aufrufen (vollständige URL mit https://) |
| `expectStatus` | `code` | HTTP-Status-Code prüfen (z.B. 200, 404) |
| `exists` | `selector` | Prüfen ob Element existiert (CSS-Selektor) |
| `containsText` | `selector`, `text` | Prüfen ob Element bestimmten Text enthält |

## Makefile Befehle

| Befehl | Beschreibung |
|--------|--------------|
| `make generate` | Generiert Cypress Tests aus `tests.json` |
| `make test` | Führt alle Cypress Tests aus |
| `make run` | Generiert und führt Tests aus (kombiniert) |
| `make clean` | Löscht alle generierten Test-Dateien |
| `make down` | Stoppt Docker Container |
| `make help` | Zeigt Hilfe an |

## Ohne Make (direkt mit Docker Compose)

```bash
# Tests generieren
docker-compose run --rm generate

# Tests ausführen
docker-compose run --rm cypress
```

## Beispiele

### Einfacher Health Check

```json
{
  "suites": [
    {
      "name": "Website Health Check",
      "tests": [
        {
          "name": "Homepage lädt",
          "steps": [
            { "action": "visit", "url": "https://meine-seite.de/" },
            { "action": "expectStatus", "code": 200 }
          ]
        }
      ]
    }
  ]
}
```

### Mehrere Seiten testen

```json
{
  "suites": [
    {
      "name": "Shop Navigation",
      "tests": [
        {
          "name": "Startseite",
          "steps": [
            { "action": "visit", "url": "https://shop.de/" },
            { "action": "expectStatus", "code": 200 },
            { "action": "exists", "selector": ".header" },
            { "action": "exists", "selector": ".product-list" },
            { "action": "containsText", "selector": "h1", "text": "Willkommen" }
          ]
        },
        {
          "name": "Produktseite",
          "steps": [
            { "action": "visit", "url": "https://shop.de/produkte" },
            { "action": "expectStatus", "code": 200 },
            { "action": "exists", "selector": ".product-grid" }
          ]
        },
        {
          "name": "Kontaktseite",
          "steps": [
            { "action": "visit", "url": "https://shop.de/kontakt" },
            { "action": "expectStatus", "code": 200 },
            { "action": "exists", "selector": "form" },
            { "action": "containsText", "selector": "h1", "text": "Kontakt" }
          ]
        }
      ]
    }
  ]
}
```

### Mehrere Suites

```json
{
  "suites": [
    {
      "name": "Shop A - Tests",
      "tests": [
        {
          "name": "Startseite",
          "steps": [
            { "action": "visit", "url": "https://shop-a.de/" },
            { "action": "expectStatus", "code": 200 }
          ]
        }
      ]
    },
    {
      "name": "Shop B - Tests",
      "tests": [
        {
          "name": "Startseite",
          "steps": [
            { "action": "visit", "url": "https://shop-b.de/" },
            { "action": "expectStatus", "code": 200 }
          ]
        }
      ]
    }
  ]
}
```

Jede Suite wird als separate `.cy.js` Datei generiert.

## Generierte Tests

Aus der JSON-Definition wird automatisch Cypress-Code generiert. Beispiel:

**Eingabe (tests.json):**
```json
{
  "suites": [{
    "name": "Shop Health Check",
    "tests": [{
      "name": "Startseite",
      "steps": [
        { "action": "visit", "url": "https://shop.de/" },
        { "action": "expectStatus", "code": 200 },
        { "action": "exists", "selector": ".product-list" },
        { "action": "containsText", "selector": "h1", "text": "Willkommen" }
      ]
    }]
  }]
}
```

**Ausgabe (cypress/e2e/generated/shop-health-check.cy.js):**
```javascript
// Generated by generate-tests.php
// Do not edit manually - changes will be overwritten

describe('Shop Health Check', () => {
  it('Startseite', () => {
    cy.intercept('GET', 'https://shop.de/').as('pageLoad');
    cy.visit('https://shop.de/');
    cy.wait('@pageLoad').its('response.statusCode').should('eq', 200);
    cy.get('.product-list').should('exist');
    cy.get('h1').should('contain.text', 'Willkommen');
  });
});
```

## Fehlerbehandlung

### Screenshots bei Fehlern

Wenn ein Test fehlschlägt, wird automatisch ein Screenshot erstellt und in `cypress/screenshots/` gespeichert.

### Exit Codes

- `0` - Alle Tests erfolgreich
- `1` - Mindestens ein Test fehlgeschlagen

Dies ermöglicht die Integration in CI/CD Pipelines:

```bash
make run || echo "Tests fehlgeschlagen!"
```

### Häufige Fehler

**Docker läuft nicht:**
```
Cannot connect to the Docker daemon
```
Lösung: Docker Desktop starten.

**tests.json nicht gefunden:**
```
Error: tests.json not found in project root.
```
Lösung: `tests.json` im Projektverzeichnis erstellen.

**Ungültiges JSON:**
```
Error: Invalid JSON in tests.json
```
Lösung: JSON-Syntax prüfen (z.B. mit einem Online-Validator).

## CSS-Selektoren Tipps

| Selektor | Beispiel | Beschreibung |
|----------|----------|--------------|
| `.class` | `.product-list` | Element mit Klasse |
| `#id` | `#main-content` | Element mit ID |
| `tag` | `h1` | HTML-Tag |
| `[attr]` | `[data-testid="login"]` | Element mit Attribut |
| `.class1.class2` | `.btn.primary` | Element mit mehreren Klassen |
| `parent child` | `.header nav` | Verschachteltes Element |

## CI/CD Integration

### GitHub Actions Beispiel

```yaml
name: E2E Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Run Tests
        run: make run

      - name: Upload Screenshots
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: cypress-screenshots
          path: cypress/screenshots
```

### GitLab CI Beispiel

```yaml
e2e-tests:
  image: docker:latest
  services:
    - docker:dind
  script:
    - apk add --no-cache make
    - make run
  artifacts:
    when: on_failure
    paths:
      - cypress/screenshots
```

## Erweiterung

Um weitere Actions hinzuzufügen, die `generateStep()` Funktion in `generate-tests.php` erweitern:

```php
case 'click':
    $selector = escapeJs($step['selector'] ?? '');
    return "    cy.get('{$selector}').click();";

case 'type':
    $selector = escapeJs($step['selector'] ?? '');
    $text = escapeJs($step['text'] ?? '');
    return "    cy.get('{$selector}').type('{$text}');";
```

## Lizenz

MIT
