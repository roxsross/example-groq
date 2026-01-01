# Dockerfile Analyzer

![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)
![Groq](https://img.shields.io/badge/Groq-API-orange.svg)
![Docker](https://img.shields.io/badge/Docker-Analyzer-2496ED.svg?logo=docker&logoColor=white)
![AI](https://img.shields.io/badge/AI-Powered-green.svg)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)
![Status](https://img.shields.io/badge/Status-Active-success.svg)

Analizador de Dockerfiles con IA que identifica problemas de seguridad y performance, y genera versiones mejoradas.

## Instalación

```bash
pip install -r requirements.txt
cp .env.example .env
# Edita .env con tu GROQ_API_KEY
```

### 🚀 API Gratuita de Groq

¿Una API gratuita con modelos de IA? Sí, existe.

**Sin tarjeta de crédito. Sin vueltas. Lista para probar.**

✔ **1000 peticiones diarias** para modelos de OpenAI  
✔ **Modelos disponibles:** Qwen 3, Kimi K2 y Llama  
✔ **Soporte para audio, voz y razonamiento**

Todo esto en Groq 👉 [groq.com](https://groq.com)

Ideal para experimentar, prototipar y aprender IA sin fricción ⚡

## Uso

```bash
python analyzer.py examples/bad.Dockerfile
```

El análisis incluye:
- Resumen ejecutivo
- Issues críticos de seguridad/performance
- Score sobre 10
- Dockerfile mejorado (guardado en `.improved`)

## Ejemplos

Ver carpeta `examples/` para comparar Dockerfiles buenos vs malos.
