#!/usr/bin/env python3
"""Make the one page index, study guide and replication reading from the compiled LyX book.

Run with an output directory, e.g. python3 scripts/build_reading_guide.py ~/Downloads.
Requires PyMuPDF and pdfLaTeX. All page numbers come from the book itself.
"""
import argparse
from pathlib import Path
import re
import subprocess
import tempfile

import pymupdf as pdf

ROOT = Path(__file__).resolve().parents[1]
BOOK = ROOT / "notes" / "Microeconomics_1_notes_by_Victor_Aguiar.pdf"
PREAMBLE = r"""\documentclass[10pt,a4paper]{article}
\usepackage[T1]{fontenc}
\usepackage[utf8]{inputenc}
\usepackage[margin=29mm,top=21mm,bottom=18mm]{geometry}
\usepackage{mathpazo,microtype,tikz}
\usepackage{hyperref}
\hypersetup{pdfauthor={Victor H. Aguiar},pdftitle={Microeconomic Theory I. Contents}}
\definecolor{ink}{HTML}{2A1D18}
\definecolor{soft}{HTML}{665249}
\definecolor{clay}{HTML}{9F462C}
\definecolor{paper}{HTML}{FFFBF3}
\definecolor{gold}{HTML}{C7983E}
\pagestyle{empty}
\setlength{\parindent}{0pt}
\newcommand{\group}[2]{\par\vskip 10pt
  {\color{clay}\itshape\fontsize{14}{17}\selectfont
    \makebox[30pt][r]{#1}\hspace{15pt}#2\par}\nopagebreak\vskip 3pt}
\newcommand{\row}[3]{\noindent
  \makebox[30pt][r]{\color{soft}#1}\hspace{15pt}#2\hfill{\color{soft}#3}\par}
\begin{document}\color{ink}\pagecolor{paper}
\begin{center}
{\fontsize{26}{31}\selectfont Microeconomic Theory I\par}
\vspace{6pt}
{\large\itshape Victor H. Aguiar\par}
\vspace{10pt}
% The stepped divider on the teaching page of the author's site.
\begin{tikzpicture}[x=1pt,y=1pt,draw=gold,line width=.5pt]
  \draw (-98,0)--(-9,0) (-28,0)--(-28,4)--(-9,4);
  \draw (98,0)--(9,0) (28,0)--(28,4)--(9,4);
  \draw (0,1)--(3,4)--(0,7)--(-3,4)--cycle;
\end{tikzpicture}
\end{center}
\fontsize{11}{17.5}\selectfont
"""
END = r"""
\vfill\centering{\small\color{soft}ECON 803\qquad Fall 2026\par}
\end{document}
"""


def tex(text):
    return re.sub(r'([&%$#_{}])', r'\\\1', text)


def reading_bounds(outline):
    start = next(i for i, (level, name, _) in enumerate(outline)
                 if level == 3 and name.startswith('Coalitions, the core'))
    stop = next(i for i in range(start + 1, len(outline)) if outline[i][0] <= 3)
    return outline[start][2] - 1, outline[stop][2] - 2


def make_guide(book, outline, first, last, target):
    def label(n):
        return book[n].get_label()

    rows = []
    chapter = 0
    appendix = 0
    back = False
    for level, name, n in outline:
        if level == 1 and re.match(r'^[IVX]+ ', name):
            roman, title = name.split(' ', 1)
            rows.append(r'\group{%s}{%s}' % (roman, tex(title)))
        if level != 2:
            continue
        if name == 'Additional Practice Reserve':
            back = True
            rows.append(r'\group{}{Practice and reference}')
        if back:
            if name.startswith(('Additional Practice Reserve', 'Weekly Problem Sets')):
                key = ''
                name = name.split(':')[0]
            else:
                key = chr(65 + appendix)
                appendix += 1
        else:
            chapter += 1
            key = str(chapter)
        rows.append(r'\row{%s}{%s}{%s}' % (key, tex(name), label(n - 1)))
        if name == 'General Equilibrium':
            rows.append(r'\row{}{\hspace{12pt}\emph{The core and replication}}{%s--%s}'
                        % (label(first), label(last)))
    if (chapter, appendix) != (15, 4):
        raise ValueError('Check the revised contents before printing the index.')
    with tempfile.TemporaryDirectory() as folder:
        src = Path(folder) / 'guide.tex'
        src.write_text(PREAMBLE + '\n'.join(rows) + END)
        result = subprocess.run(['pdflatex', '-halt-on-error', '-interaction=nonstopmode', src.name],
                                cwd=folder, capture_output=True, text=True)
        if result.returncode or 'Overfull' in result.stdout:
            raise ValueError(result.stdout[-3000:])
        with pdf.open(src.with_suffix('.pdf')) as doc:
            if len(doc) != 1:
                raise ValueError('The chapter guide must fit on one page.')
            doc.save(target / 'ECON803_Chapter_Guide.pdf', garbage=4, deflate=True)
            doc[0].get_pixmap(matrix=pdf.Matrix(1.4, 1.4)).save(target / 'ECON803_Chapter_Guide.png')


def make_reading(book, outline, first, last, target):
    if 'replica theorem' not in book[last].get_text():
        raise ValueError('Check the section boundaries in the revised book.')
    with pdf.open() as doc:
        doc.insert_pdf(book, from_page=first, to_page=last, links=False)
        doc.set_page_labels([dict(startpage=0, prefix='', style='D',
                                  firstpagenum=int(book[first].get_label()))])
        headings = [[1, 'The core and replication', 1]]
        headings += [[2, title, n - first] for level, title, n in outline
                     if level == 4 and first < n <= last + 1]
        headings.append([2, 'The replica theorem', len(doc)])
        doc.set_toc(headings, collapse=0)
        doc.set_metadata(dict(title='The core and replication', author=book.metadata['author'],
                              subject=book.metadata['title']))
        doc.save(target / 'ECON803_Core_and_Replication.pdf', garbage=4, deflate=True)


def make_study(book, outline, target):
    title = 'How to study microeconomics in the age of AI'
    lab = 'What did we prove about Ana?'
    pages = {name: n - 1 for level, name, n in outline if level == 1}
    first, last = pages[title], pages[lab]
    if last != first + 1 or 'Close the laptop' not in book[last].get_text():
        raise ValueError('Check the page breaks of the study exercise.')
    with pdf.open() as doc:
        doc.insert_pdf(book, from_page=first, to_page=last)
        doc.set_toc([[1, title, 1], [1, lab, 2]])
        doc.set_metadata(dict(title=title, author=book.metadata['author'],
                              subject=book.metadata['title']))
        doc.set_page_labels([dict(startpage=i, prefix=book[n].get_label(), style='')
                             for i, n in enumerate((first, last))])
        doc.save(target / 'ECON803_Studying_Microeconomics.pdf', garbage=4, deflate=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('destination', type=Path)
    target = parser.parse_args().destination
    target.mkdir(exist_ok=True, parents=True)
    with pdf.open(BOOK) as book:
        outline = book.get_toc()
        first, last = reading_bounds(outline)
        make_study(book, outline, target)
        make_guide(book, outline, first, last, target)
        make_reading(book, outline, first, last, target)
        print(f'Chapter guide and reading, pp. {book[first].get_label()} to {book[last].get_label()}')


if __name__ == '__main__':
    main()
