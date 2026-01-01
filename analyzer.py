#!/usr/bin/env python3
"""Analizador simple de Dockerfiles con IA"""
from openai import OpenAI
import os
import sys
from dotenv import load_dotenv

load_dotenv()

def analyze_dockerfile(content):
    """Analiza Dockerfile"""
    client = OpenAI(
        api_key=os.getenv("GROQ_API_KEY"),
        base_url="https://api.groq.com/openai/v1"
    )
    
    system = """Eres un experto DevOps/SRE especializado en containerización y seguridad.
Analiza Dockerfiles con enfoque en producción, seguridad y performance."""

    prompt = f"""Analiza este Dockerfile para producción:
```dockerfile
{content}
```

Proporciona:
1. **Resumen Ejecutivo** (2-3 líneas): Estado general y acción requerida
2. **Issues Críticos**: Seguridad y performance (máximo 5 puntos)
3. **Score**: X/10 con justificación breve
4. **Dockerfile Mejorado**: Versión production-ready con comentarios explicativos

Formato del Dockerfile:
```dockerfile
# [tu código aquí]
```

Sé directo y accionable."""

    response = client.chat.completions.create(
        model="llama-3.3-70b-versatile",
        messages=[
            {"role": "system", "content": system},
            {"role": "user", "content": prompt}
        ],
        temperature=0.2,
        max_tokens=2500
    )
    
    return response.choices[0].message.content


def extract_dockerfile(ai_response):
    """Extrae el Dockerfile mejorado del análisis"""
    try:
        start = ai_response.find("```dockerfile")
        if start == -1:
            return None
        start += len("```dockerfile\n")
        
        end = ai_response.find("```", start)
        if end == -1:
            return None
            
        return ai_response[start:end].strip()
    except:
        return None


def main():
    if not os.getenv("GROQ_API_KEY"):
        print("ERROR: Set GROQ_API_KEY in environment")
        sys.exit(1)
    
    # Obtener archivo
    path = sys.argv[1] if len(sys.argv) > 1 else "Dockerfile"
    
    try:
        with open(path) as f:
            content = f.read()
    except FileNotFoundError:
        print(f"ERROR: File not found: {path}")
        sys.exit(1)
    
    print(f"\n🔍 Analyzing {path}...\n")
    result = analyze_dockerfile(content)
    print(result)
    
    improved = extract_dockerfile(result)
    if improved:
        output_path = f"{path}.improved"
        with open(output_path, 'w') as f:
            f.write(improved)
        print(f"\n✅ Improved Dockerfile saved → {output_path}\n")
    else:
        print("\n⚠️ No improved Dockerfile found in response\n")


if __name__ == "__main__":
    main()