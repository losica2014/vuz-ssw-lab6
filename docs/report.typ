#import "@local/modern-g7-32:0.1.0": gost, abstract, annexes, title-templates

#show: gost.with(
  title-template: title-templates.plain,
  ministry: "Министерство цифрового развития, связи и массовых коммуникаций Российской Федерации",
  organization: (
    full: "Ордена Трудового Красного Знамени Федеральное государственное бюджетное образовательное учреждение высшего образования\n«Московский технический университет связи и информатики»"
  ),
  department: "Системное программирование",
  discipline: "Системное программное обеспечение",
  work-number: 6,
  work-variant: 16,
  subject: "Построение простейшего дерева вывода",
  city: "Москва",
  year: 2025,
  performers: (name: "Лозицкий А. Д.", position: "студент группы БФИ2202"),
  reviewer: (name: "Алексанян Д. А.", gender: "f"),
  hide-titlepage-footer: true
)

#outline()

= Введение

Цель работы: изучение основных понятий теории грамматик простого и операторного
предшествования, ознакомление с алгоритмами синтаксического анализа (разбора) для некоторых классов КС-грамматик, получение практических навыков создания простейшего синтаксического анализатора для заданной грамматики операторного предшествования.

Задачи:

1. Выбрать вариант задания в соответствии с номером в журнале.
2. Построить множества крайних левых и крайних правых символов, множества крайних правых и крайних левых терминальных символов и матрицу операторного предшествования для заданной грамматики (если для построения синтаксического распознавателя предполагается использовать другой механизм, отличный от грамматик операторного предшествования, то форму его надо предварительно согласовать).
3. Выполнить разбор простейшего примера вручную по правилам заданной грамматики, убедиться, что разбор выполняется корректно.
4. Включить выполненный расчет в отчет по работе.
5. Написать и отладить программу.
6. Подготовить и защитить отчет, продемонстрировать работу программы.

= Теоретическая часть

== Анализ грамматики

Согласно варианту допустимыми лексемами `a` языка являются: Идентификаторы, строковые константы (в двойных кавычках).

Ниже представлена грамматика языка, записанная в форме Бэкуса-Наура.

```
S -> F
F -> if E then T else F | if E then F | a:=a
T -> F;E;F| ;E;F | F;E; | ;E;
E -> a<a | a>a | a=a
```

Ниже показано построение крайних левых и крайних правых символов (табл. @lru-1~--~@lru-2).

#figure(
  table(
    [Символ], $L(U)$, $R(U)$,
    [S],[F],[F],
    [F],[if, a],[F, a],
    [T],[F, ;],[F, ;],
    [E],[a],[a],
    columns: (auto, 1fr, 1fr)
  ),
  caption: [Крайние символы (шаг 1)]
) <lru-1>

#figure(
  table(
    [Символ], [L(U)], [R(U)],
    [S],[F, if, a],[F, a],
    [F],[if, a],[F, a],
    [T],[F, ;, if, a],[F, ;, a],
    [E],[a],[a],
    columns: (auto, 1fr, 1fr)
  ),
  caption: [Крайние символы (шаг 2)]
) <lru-2>

Ниже показано построение крайних левых и крайних правых терминальных символов (табл. @lrtu-1~--~@lrtu-2).

#figure(
  table(
    [Символ], $L_t (U)$, $R_t (U)$,
    [S],[],[],
    [F],[if, a],[else, then, a],
    [T],[;],[;],
    [E],[a],[a],
    columns: (auto, 1fr, 1fr)
  ),
  caption: [Крайние терминальные символы (шаг 1)]
) <lrtu-1>

#figure(
  table(
    [Символ], $L_t (U)$, $R_t (U)$,
    [S],[if, a],[else, then, a],
    [F],[if, a],[else, then, a],
    [T],[;, if, a],[;, else, then, a],
    [E],[a],[a],
    columns: (auto, 1fr, 1fr)
  ),
  caption: [Крайние терминальные символы (шаг 2)]
) <lrtu-2>

В таблице @mat изображена матрица операторного предшествования.

#figure(
  table(
    [], [if], [then], [else], [a], [;], [<], [>], [=], [:=], [\$],
    [if], $$, $eq dot$, $$, $lt.dot$, $$, $$, $$, $$, $$, $$,
    [then], $lt.dot$, $$, $gt.dot$, $lt.dot$, $lt.dot gt.dot$, $$, $$, $$, $$, $gt.dot$,
    [else], $lt.dot$, $$, $gt.dot$, $lt.dot$, $gt.dot$, $$, $$, $$, $$, $gt.dot$,
    [a], $$, $gt.dot$, $gt.dot$, $$, $gt.dot$, $eq dot$, $eq dot$, $eq dot$, $eq dot$, $gt.dot$,
    [;], $lt.dot$, $$, $gt.dot$, $lt.dot$, $eq dot$, $$, $$, $$, $$, $$,
    [<], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$,
    [>], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$,
    [=], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$,
    [:=], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$,
    [^], $lt.dot$, $$, $$, $lt.dot$, $$, $$, $$, $$, $$, $$,
    columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr)
  ),
  caption: [Матрица операторного предшествования]
) <mat>

Как видно, существует конфликт для последовательности из оператора `then`, за которым следует оператор `;`.

Исходя из правила `T -> F;E;` следует, что символ `;` следует за нетерминалом `F`, который заканчивается на терминальные символы $R_t (F) = #`else`, #`then`, #`a`$. Значит $#`then` gt.dot #`;`$.

Исходя из правила `F -> if e then T else F` следует, что символ `then` следует перед нетерминалом `T`, который начинается с терминальных символов $L_t (T) = #`;`, #`if`, #`a`$. Значит $#`then` lt.dot #`;`$.

Следовательно, в исходном виде грамматика не является рассматриваемой грамматикой операторного предшествования.

== Исправление проблем

Для исправления этой проблемы внесём 2 новых терминальных символа `(` и `)`. Изменим часть правил, а именно заменим правило `F -> if E then T else F` на правило `if E then (T) else F`.

Ниже представлена грамматика языка, записанная в форме Бэкуса-Наура.

```
S -> F
F -> if E then (T) else F | if E then F | a:=a
T -> F;E;F| ;E;F | F;E; | ;E;
E -> a<a | a>a | a=a
```

Таблицы крайних левых и крайних правых символов, терминальных символов не поменяются.

В таблице @newmat изображена новая матрица операторного предшествования.

#figure(
  table(
    [], [if], [then], [else], [a], [;], [<], [>], [=], [:=], [(], [)], [\$],
    [if], $$, $eq dot$, $$, $lt.dot$, $$, $$, $$, $$, $$, $$, $$, $$,
    [then], $lt.dot$, $$, $gt.dot$, $lt.dot$, $gt.dot$, $$, $$, $$, $$, $eq dot$, $gt.dot$, $gt.dot$,
    [else], $lt.dot$, $$, $gt.dot$, $lt.dot$, $gt.dot$, $$, $$, $$, $$, $$, $gt.dot$, $gt.dot$,
    [a], $$, $gt.dot$, $gt.dot$, $$, $gt.dot$, $eq dot$, $eq dot$, $eq dot$, $eq dot$, $$, $gt.dot$, $gt.dot$,
    [;], $lt.dot$, $$, $$, $lt.dot$, $eq dot$, $$, $$, $$, $$, $$, $gt.dot$, $$,
    [<], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$, $$, $$,
    [>], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$, $$, $$,
    [=], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$, $$, $$,
    [:=], $$, $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$, $$, $$,
    [(], $lt.dot$, $eq dot$, $$, $lt.dot$, $lt.dot$, $$, $$, $$, $$, $$, $eq dot$, $$,
    [)], $$, $$, $eq dot$, $$, $$, $$, $$, $$, $$, $$, $$, $$,
    [^], $lt.dot$, $$, $$, $lt.dot$, $$, $$, $$, $$, $$, $$, $$, $$,
    columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr)
  ),
  caption: [Матрица операторного предшествования]
) <newmat>

Как видно из получившейся матрицы, теперь конфликтов нет, грамматика является грамматикой операторного предшествования.

== Разбор простейшего примера

Рассмотрим пример синтаксического анализа программы, написанной на анализируемом языке (листинг @example1), опустив детали лексического анализа и обозначая идентификаторы и строки как "`a`".

#figure(
  ```
  if a > a then (a := a; a < a;) else a := a
  ```,
  caption: [Пример корректно составленной программы]
) <example1>

При синтаксическом разборе будет использована остовная грамматика со следующими правилами:

1. `E -> if E then (E) else E`
2. `E -> if E then E`
3. `E -> a := a`
4. `E -> E ; E ; E`
5. `E -> ; E ; E`
6. `E -> E ; E ;`
7. `E -> ; E ;`
8. `E -> a < a`
9. `E -> a > a`
10. `E -> a = a`

При разборе будет использован конечный автомат с "магазинной памятью" (то есть имеющий стек) (далее -- МП-автомат) и разбор методом "сдвиг-свёртка".
В данной работе принят следующий формат записи состояния разбора строки с использованием МП-автомата:
`{<неразобранная часть строки> | <содержимое стека> | <последовательность применённых правил>} <действие>`. Действия МП-автомата обозначаются следующим образом: сдвиг -- "`п`", свёртка -- "`с`". Символ начала строки обозначен "`?н`", а окончания строки - "`?к`". Добавленные в стек символы записываются справа. Считывание производится для крайнего левого символа в неразобранной части строки. Применённые правила записываются в порядке их применения, справа - последнее.

Шаги синтаксического разбора (для примера в листинге @example1):

1. `{if a > a then ( a := a ; a < a ; ) else a := a ?к | ?н | } п`
2. `{a > a then ( a := a ; a < a ; ) else a := a ?к | ?н if | } п`
3. `{> a then ( a := a ; a < a ; ) else a := a ?к | ?н if a | } п`
4. `{a then ( a := a ; a < a ; ) else a := a ?к | ?н if a > | } п`
5. `{then ( a := a ; a < a ; ) else a := a ?к | ?н if a > a | } с`
6. `{then ( a := a ; a < a ; ) else a := a ?к | ?н if E | 9} п`
7. `{( a := a ; a < a ; ) else a := a ?к | ?н if E then | 9} п`
8. `{a := a ; a < a ; ) else a := a ?к | ?н if E then ( | 9} п`
9. `{:= a ; a < a ; ) else a := a ?к | ?н if E then ( a | 9} п`
10. `{a ; a < a ; ) else a := a ?к | ?н if E then ( a := | 9} п`
11. `{; a < a ; ) else a := a ?к | ?н if E then ( a := a | 9} с`
12. `{; a < a ; ) else a := a ?к | ?н if E then ( E | 9 3} п`
13. `{a < a ; ) else a := a ?к | ?н if E then ( E ; | 9 3} п`
14. `{< a ; ) else a := a ?к | ?н if E then ( E ; a | 9 3} п`
15. `{a ; ) else a := a ?к | ?н if E then ( E ; a < | 9 3} п`
16. `{; ) else a := a ?к | ?н if E then ( E ; a < a | 9 3} с`
17. `{; ) else a := a ?к | ?н if E then ( E ; E | 9 3 8} п`
18. `{) else a := a ?к | ?н if E then ( E ; E ; | 9 3 8} с`
19. `{) else a := a ?к | ?н if E then ( E | 9 3 8 6} п`
20. `{else a := a ?к | ?н if E then ( E ) | 9 3 8 6} п`
21. `{a := a ?к | ?н if E then ( E ) else | 9 3 8 6} п`
22. `{:= a ?к | ?н if E then ( E ) else a | 9 3 8 6} п`
23. `{a ?к | ?н if E then ( E ) else a := | 9 3 8 6} п`
24. `{?к | ?н if E then ( E ) else a := a | 9 3 8 6} с`
25. `{?к | ?н if E then ( E ) else E | 9 3 8 6 3} с`
26. `{?к | ?н E | 9 3 8 6 3 1}`

МП-автомат перешёл в конечное состояние, в стеке находятся только символ начала строки и один нетерминал, вся исходная строка считана. Строка принята.

Проверим корректность полученной цепочки правил. Соберём строку, соответствующую ей.

1. `E | 9 3 8 6 3 1`
2. `if E then (E) else E | 9 3 8 6 3`
3. `if E then (E) else a := a | 9 3 8 6`
4. `if E then (E ; E ;) else a := a | 9 3 8`
5. `if E then (E ; a < a ;) else a := a | 9 3`
6. `if E then (a := a ; a < a ;) else a := a | 9`
7. `if a > a then (a := a ; a < a ;) else a := a`

Строка соответствует исходной, разбор проведён корректно.

= Составление и отладка программы

== Составление программы

Ниже в приложении @sources находится исходный код составленной программы, производящей лексический и синтаксический разбор рассматриваемого языка.

== Отладка программы

Для проверки работы программы будут использованы строки, приведённые в листингах @example1~--~@example4.

#figure(
  raw(read("/test/test_soft_fail1.txt")),
  caption: [Пример некорректно составленной программы]
) <example2>

#figure(
  raw(read("/test/test_soft_fail2.txt")),
  caption: [Пример некорректно составленной программы]
) <example3>

#figure(
  raw(read("/test/test_hard_fail.txt")),
  caption: [Пример некорректно составленной программы]
) <example4>

#figure(
  ```
  > dart run lab6 -i test/test_ok.txt
  Дерево:
  EXPR[
    null
    [1:1] TokenType.IF (value="if")
    EXPR[
      [1:4] TokenType.IDENTIFIER (value="a")
      [1:6] TokenType.COMPARISON_MORE (value=">")
      [1:8] TokenType.IDENTIFIER (value="a")
    ]
    [1:10] TokenType.THEN (value="then")
    [1:15] TokenType.OPEN_PARENTHESIS (value="(")
    EXPR[
      EXPR[
        [1:16] TokenType.IDENTIFIER (value="a")
        [1:18] TokenType.ASSIGNMENT (value=":=")
        [1:21] TokenType.IDENTIFIER (value="a")
      ]
      [1:22] TokenType.SEMICOLON (value=";")
      EXPR[
        [1:24] TokenType.IDENTIFIER (value="a")
        [1:26] TokenType.COMPARISON_LESS (value="<")
        [1:28] TokenType.IDENTIFIER (value="a")
      ]
      [1:29] TokenType.SEMICOLON (value=";")
    ]
    [1:30] TokenType.CLOSE_PARENTHESIS (value=")")
    [1:32] TokenType.ELSE (value="else")
    EXPR[
      [1:37] TokenType.IDENTIFIER (value="a")
      [1:39] TokenType.ASSIGNMENT (value=":=")
      [1:42] TokenType.IDENTIFIER (value="a")
    ]
  ]
  ```,
  caption: [Вывод программы при синтаксическом разборе примера из листинга~@example1]
)

#figure(
  ```
  > dart run lab6 -i .\test\test_soft_fail1.txt
  Дерево:
  EXPR[
    null
    [1:1] TokenType.IF (value="if")
    EXPR[
      [1:4] TokenType.IDENTIFIER (value="a")
      [1:6] TokenType.COMPARISON_MORE (value=">")
      [1:8] TokenType.IDENTIFIER (value="a")
    ]
    [1:10] TokenType.THEN (value="then")
    [1:15] TokenType.OPEN_PARENTHESIS (value="(")
    EXPR[
      EXPR[
        [1:16] TokenType.IDENTIFIER (value="a")
        [1:18] TokenType.ASSIGNMENT (value=":=")
        [1:21] TokenType.IDENTIFIER (value="a")
      ]
      [1:22] TokenType.SEMICOLON (value=";")
      EXPR[
        [1:24] TokenType.IDENTIFIER (value="a")
        [1:26] TokenType.ASSIGNMENT (value=":=")
        [1:29] TokenType.IDENTIFIER (value="a")
      ]
      [1:30] TokenType.SEMICOLON (value=";")
    ]
    [1:31] TokenType.CLOSE_PARENTHESIS (value=")")
    [1:33] TokenType.ELSE (value="else")
    EXPR[
      [1:38] TokenType.IDENTIFIER (value="a")
      [1:40] TokenType.ASSIGNMENT (value=":=")
      [1:43] TokenType.IDENTIFIER (value="a")
    ]
  ]
  ```,
  caption: [Вывод программы при синтаксическом разборе примера из листинга~@example2]
)

#figure(
  ```
  > dart run lab6 -i .\test\test_soft_fail2.txt
  Дерево:
  EXPR[
    null
    [1:1] TokenType.IF (value="if")
    EXPR[
      [1:4] TokenType.IDENTIFIER (value="a")
      [1:6] TokenType.COMPARISON_MORE (value=">")
      [1:8] TokenType.IDENTIFIER (value="a")
    ]
    [1:10] TokenType.THEN (value="then")
    [1:15] TokenType.OPEN_PARENTHESIS (value="(")
    EXPR[
      EXPR[
        [1:16] TokenType.IDENTIFIER (value="a")
        [1:18] TokenType.ASSIGNMENT (value=":=")
        [1:21] TokenType.IDENTIFIER (value="a")
      ]
      [1:22] TokenType.SEMICOLON (value=";")
      EXPR[
        [1:24] TokenType.IDENTIFIER (value="a")
        [1:26] TokenType.ASSIGNMENT (value=":=")
        [1:29] TokenType.IDENTIFIER (value="a")
      ]
      [1:30] TokenType.SEMICOLON (value=";")
    ]
    [1:31] TokenType.CLOSE_PARENTHESIS (value=")")
    [1:33] TokenType.ELSE (value="else")
    EXPR[
      [1:38] TokenType.IDENTIFIER (value="a")
      [1:40] TokenType.ASSIGNMENT (value=":=")
      [1:43] TokenType.IDENTIFIER (value="a")
    ]
  ]
  ```,
  caption: [Вывод программы при синтаксическом разборе примера из листинга~@example3]
)

#figure(
  ```
  > dart run lab6 -i .\test\test_hard_fail.txt
  Exception: Не найдено правило в матрице операторного предшествования. ([1:16] TokenType.IDENTIFIER (value="a"), [1:18] TokenType.IDENTIFIER (value="a"))
  ```,
  caption: [Вывод программы при синтаксическом разборе примера из листинга~@example4]
)

= Заключение

В ходе выполнения работы изучены основные понятия теории грамматик простого и операторного
предшествования, произведено ознакомление с алгоритмами синтаксического анализа (разбора) для некоторых классов КС-грамматик, получены практические навыки создания простейшего синтаксического анализатора для заданной грамматики операторного предшествования.

#show: annexes

= Исходный код программы <sources>

#{
  let files = (
    "bin/lab6.dart",
    "lib/lab6.dart",
    "lib/src/types.dart",
    "lib/src/exceptions.dart",
    "lib/src/tables.dart",
    "lib/src/lexer.dart",
    "lib/src/syntax.dart",
  )

  for file in files {
    figure(
      raw(read("/" + file), lang: "dart"),
      caption: [Содержимое файла #file]
    )
  }
}