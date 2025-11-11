import 'types.dart';

class Expr {
  List children;

  Expr(this.children);

  @override
  String toString() => "EXPR[${children.toString()}";

  String toStringTree([int depth = 0]) => """
${'\t'*depth}EXPR[
${children.map((e) => switch(e) {Expr expr => expr.toStringTree(depth + 1), _ => '\t' * (depth + 1) + e.toString()}).join('\n')}
${'\t'*depth}]""";
}

enum _Precedence { less, baze, more }

class SyntaxParser {
  SyntaxParser({this.debug = false});

  final bool debug;

  final Map<(TokenType?, TokenType?), _Precedence> _precedence = {
    (TokenType.IF, TokenType.THEN) : _Precedence.baze,
    (TokenType.IF, TokenType.IDENTIFIER) : _Precedence.less,
    (TokenType.IF, TokenType.STRING_LITERAL) : _Precedence.less,

    (TokenType.THEN, TokenType.IF) : _Precedence.less,
    (TokenType.THEN, TokenType.ELSE) : _Precedence.more,
    (TokenType.THEN, TokenType.IDENTIFIER) : _Precedence.less,
    (TokenType.THEN, TokenType.STRING_LITERAL) : _Precedence.less,
    (TokenType.THEN, TokenType.SEMICOLON) : _Precedence.more,
    (TokenType.THEN, TokenType.OPEN_PARENTHESIS) : _Precedence.baze,
    (TokenType.THEN, TokenType.CLOSE_PARENTHESIS) : _Precedence.more,
    (TokenType.THEN, null) : _Precedence.more,

    (TokenType.ELSE, TokenType.IF) : _Precedence.less,
    (TokenType.ELSE, TokenType.ELSE) : _Precedence.more,
    (TokenType.ELSE, TokenType.IDENTIFIER) : _Precedence.less,
    (TokenType.ELSE, TokenType.STRING_LITERAL) : _Precedence.less,
    (TokenType.ELSE, TokenType.SEMICOLON) : _Precedence.more,
    (TokenType.ELSE, TokenType.CLOSE_PARENTHESIS) : _Precedence.more,
    (TokenType.ELSE, null) : _Precedence.more,

    (TokenType.IDENTIFIER, TokenType.THEN) : _Precedence.more,
    (TokenType.IDENTIFIER, TokenType.ELSE) : _Precedence.more,
    (TokenType.IDENTIFIER, TokenType.SEMICOLON) : _Precedence.more,
    (TokenType.IDENTIFIER, TokenType.COMPARISON_LESS) : _Precedence.baze,
    (TokenType.IDENTIFIER, TokenType.COMPARISON_MORE) : _Precedence.baze,
    (TokenType.IDENTIFIER, TokenType.COMPARISON_EQUAL) : _Precedence.baze,
    (TokenType.IDENTIFIER, TokenType.ASSIGNMENT) : _Precedence.baze,
    (TokenType.IDENTIFIER, TokenType.CLOSE_PARENTHESIS) : _Precedence.more,
    (TokenType.IDENTIFIER, null) : _Precedence.more,

    (TokenType.STRING_LITERAL, TokenType.THEN) : _Precedence.more,
    (TokenType.STRING_LITERAL, TokenType.ELSE) : _Precedence.more,
    (TokenType.STRING_LITERAL, TokenType.SEMICOLON) : _Precedence.more,
    (TokenType.STRING_LITERAL, TokenType.COMPARISON_LESS) : _Precedence.baze,
    (TokenType.STRING_LITERAL, TokenType.COMPARISON_MORE) : _Precedence.baze,
    (TokenType.STRING_LITERAL, TokenType.COMPARISON_EQUAL) : _Precedence.baze,
    (TokenType.STRING_LITERAL, TokenType.ASSIGNMENT) : _Precedence.baze,
    (TokenType.STRING_LITERAL, TokenType.CLOSE_PARENTHESIS) : _Precedence.more,
    (TokenType.STRING_LITERAL, null) : _Precedence.more,

    (TokenType.SEMICOLON, TokenType.IF) : _Precedence.less,
    (TokenType.SEMICOLON, TokenType.IDENTIFIER) : _Precedence.less,
    (TokenType.SEMICOLON, TokenType.STRING_LITERAL) : _Precedence.less,
    (TokenType.SEMICOLON, TokenType.CLOSE_PARENTHESIS) : _Precedence.more,
    (TokenType.SEMICOLON, TokenType.SEMICOLON) : _Precedence.baze,
    
    (TokenType.COMPARISON_LESS, TokenType.IDENTIFIER) : _Precedence.baze,
    (TokenType.COMPARISON_MORE, TokenType.IDENTIFIER) : _Precedence.baze,
    (TokenType.COMPARISON_EQUAL, TokenType.IDENTIFIER) : _Precedence.baze,
    (TokenType.COMPARISON_LESS, TokenType.STRING_LITERAL) : _Precedence.baze,
    (TokenType.COMPARISON_MORE, TokenType.STRING_LITERAL) : _Precedence.baze,
    (TokenType.COMPARISON_EQUAL, TokenType.STRING_LITERAL) : _Precedence.baze,

    (TokenType.ASSIGNMENT, TokenType.IDENTIFIER) : _Precedence.baze,
    (TokenType.ASSIGNMENT, TokenType.STRING_LITERAL) : _Precedence.baze,

    (TokenType.OPEN_PARENTHESIS, TokenType.IF) : _Precedence.less,
    (TokenType.OPEN_PARENTHESIS, TokenType.THEN) : _Precedence.baze,
    (TokenType.OPEN_PARENTHESIS, TokenType.IDENTIFIER) : _Precedence.less,
    (TokenType.OPEN_PARENTHESIS, TokenType.STRING_LITERAL) : _Precedence.less,
    (TokenType.OPEN_PARENTHESIS, TokenType.SEMICOLON) : _Precedence.less,
    (TokenType.OPEN_PARENTHESIS, TokenType.CLOSE_PARENTHESIS) : _Precedence.baze,

    (TokenType.CLOSE_PARENTHESIS, TokenType.ELSE) : _Precedence.baze,
    
    (null, TokenType.IF) : _Precedence.less,
    (null, TokenType.IDENTIFIER) : _Precedence.less,
    (null, TokenType.STRING_LITERAL) : _Precedence.less
  };

  Expr parse(List<Lexem> lexems) {
    List<Lexem?> unparsed = [...lexems, null];
    List stack = [null];

    while(true) {
      final stackTopTerminalSymbol = stack.lastWhere((e) => e is Lexem || e == null)?.type; // s_j
      final currentLexem = unparsed[0]; // a_i
      final currentSymbol = currentLexem?.type;

      if(!_precedence.containsKey((stackTopTerminalSymbol, currentSymbol)))
        throw Exception("Не найдено правило в матрице операторного предшествования. (${stack.lastWhere((e) => e is Lexem || e == null)}, $currentLexem)");

      final _rule = _precedence[(stackTopTerminalSymbol, currentSymbol)]!;

      if(debug) print("{$unparsed | $stack }, rule = $_rule");

      switch(_rule) {
        case _Precedence.less:
        case _Precedence.baze:
          unparsed.removeAt(0);
          stack.add(currentLexem);
          break;
        case _Precedence.more:
          int i = stack.length - 2;
          TokenType lastTerminal = stack.lastWhere((e) => e is Lexem).type;
          while(i >= 0) {
            if(stack[i] is Lexem) {
              final left = (stack[i] as Lexem).type;
              final right = lastTerminal;
              if(_precedence.containsKey((left, right))) {
                final precedence = _precedence[(left, right)]!;
                if(precedence == _Precedence.baze) {
                  lastTerminal = left;
                  i--;
                  continue;
                } else if(precedence == _Precedence.more) {
                  throw Exception();
                } else {
                  break;
                }
              }
            } else {
              i--;
            }
          }
          final subExpr = stack.sublist(i + 1, stack.length);
          if(debug) print("Выделено выражение: $subExpr");
          stack.removeRange(i + 1, stack.length);
          stack.add(Expr(subExpr));
          if(debug) print("Новый стек: $stack");
          break;
      }

      if(currentSymbol == null) break;
    }

    return Expr(stack);
  }
}