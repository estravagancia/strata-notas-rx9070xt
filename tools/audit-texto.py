#!/usr/bin/env python3
r"""Auditoría de texto generado en los ficheros del repo. Dos comprobaciones:

  python3 tools/audit-texto.py .            # ideogramas (CJK/kana/hangul) en todo el texto
  python3 tools/audit-texto.py --tildes .   # sospechas de tilde caída en los .md

Por qué cada una:
- Los ideogramas se buscan por el *nombre* Unicode del carácter. `grep -P '\p{Han}'`
  no vale en esta máquina: cuenta como ideograma una tilde española (sonda:
  `printf 'conversación\n' | grep -cP '\p{Han}'` = 1), así que no permite afirmar
  ni presencia ni ausencia. Ver la skill `calidad-texto`.
- La tilde caída es otro síntoma: el texto sale sin acentos y sin caracteres extraños,
  así que la comprobación de ideogramas no lo ve. Es heurística y puede dar falsos
  positivos (solo se aplica a los .md, fuera de bloques de código), por eso se listan
  como sospechas y se deciden a mano.

El guion no escribe nada: solo lista fichero, línea y el hallazgo. Antes de contar quita lo que está
entre comillas tipográficas, `"…"` o `code` y las rutas y URLs: en este repo se citan textos ajenos y
salidas de logs, y un ideograma citado a propósito no es un síntoma (es la regla de la skill
`calidad-texto`). Lo que queda fuera de las citas es lo que se audita.
"""

import os
import re
import sys
import unicodedata

IDIOMAS = ('CJK', 'KANA', 'YI RADICAL', 'HANGUL')

# Formas sin tilde -> forma correcta. Solo palabras que en español llevan siempre
# tilde; aun así un identificador de código o una cita ajena pueden coincidir.
TILDES = {
    'sesion': 'sesión', 'metodo': 'método', 'numero': 'número', 'linea': 'línea',
    'ultima': 'última', 'ultimo': 'último', 'unico': 'único', 'unica': 'única',
    'proximo': 'próximo', 'proxima': 'próxima', 'dia': 'día', 'dias': 'días',
    'corrio': 'corrió', 'corrigio': 'corrigió', 'decia': 'decía', 'habia': 'había',
    'ademas': 'además', 'tambien': 'también', 'aqui': 'aquí', 'asi': 'así',
    'despues': 'después', 'mas': 'más', 'conclusion': 'conclusión', 'area': 'área',
    'extension': 'extensión', 'version': 'versión', 'posicion': 'posición',
}

EXTEENSIONES_TEXTO = ('.md', '.py', '.sh', '.json', '.txt', '.patch')
SIN_CITAS = re.compile(r'`[^`]*`|«[^»]*»|“[^”]*”|"[^"]*"|https?://\S+|\S*/\S+|\[[a-z-]+:[^\]]*\]|^[a-z_]+: ?')
FORMAS = re.compile(r'\b(' + '|'.join(sorted(TILDES, key=len, reverse=True)) + r')\b', re.IGNORECASE)


def ideogramas(linea):
    hits = []
    for caracter in linea:
        if ord(caracter) < 0x80:
            continue
        nombre = unicodedata.name(caracter, '')
        if any(p in nombre for p in IDIOMAS):
            hits.append(caracter)
    return hits


def ficheros(raiz):
    if os.path.isfile(raiz):
        yield raiz
        return
    for carpeta, _, archivos in os.walk(raiz):
        if '.git' in carpeta:
            continue
        for nombre in archivos:
            if nombre.endswith(EXTEENSIONES_TEXTO):
                yield os.path.join(carpeta, nombre)


def leer(ruta):
    with open(ruta, encoding='utf-8', errors='replace') as fichero:
        return fichero.read().split('\n')


def main(argumentos):
    modo_tildes = '--tildes' in argumentos
    raices = [a for a in argumentos if not a.startswith('--')] or ['.']
    total = 0
    dentro_de_codigo = False
    for raiz in raices:
      for ruta in sorted(ficheros(raiz)):
        for numero, linea in enumerate(leer(ruta), 1):
            if linea.lstrip().startswith('```'):
                dentro_de_codigo = not dentro_de_codigo
                continue
            if modo_tildes:
                if not ruta.endswith('.md') or dentro_de_codigo:
                    continue
                blanca = SIN_CITAS.sub(' ', linea)
                encontrados = sorted({m.group(1).lower() for m in FORMAS.finditer(blanca)})
                if encontrados:
                    total += 1
                    detalle = ', '.join(f + '→' + TILDES[f] for f in encontrados)
                    print('%s:%d :: %s' % (ruta, numero, detalle))
            else:
                hits = ideogramas(SIN_CITAS.sub(' ', linea))
                if hits:
                    total += 1
                    marca = ' '.join(c + '(' + hex(ord(c)) + ')' for c in hits)
                    print('%s:%d :: %s' % (ruta, numero, marca))
    if modo_tildes:
        print('sospechas de tilde caída (revisar a mano):', total)
    else:
        print('líneas con ideogramas:', total)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
