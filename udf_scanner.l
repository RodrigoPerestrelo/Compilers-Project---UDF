%option c++ prefix="udf_scanner_" outfile="udf_scanner.cpp"
%option stack noyywrap yylineno 8bit debug
%{ 
// make relevant includes before including the parser's tab file
#include <string>
#include <sstream>
#include <cdk/ast/sequence_node.h>
#include <cdk/ast/expression_node.h>
#include <cdk/ast/lvalue_node.h>
#include "udf_parser.tab.h"

static std::ostringstream strlit;

// don't change this
#define yyerror LexerError
%}

SPACE     ([ \t\r]|\n)
INT       [[:digit:]]+
LETTER    [A-Za-z_]

%x X_COMMENT X_STRING X_SPECIALSEQ


%%
 /*yydebug=1; set_debug(1);*/


  /* ====================================================================== */
  /* ====[                        OPERADORES                          ]==== */
  /* ====================================================================== */

"sizeof"			                return tSIZEOF;
">="                          return tGE;
"<="                          return tLE;
"=="                          return tEQ; 
"!="                          return tNE;
"&&"                          return tAND;
"||"                          return tOR;
[\[\]()]                      return *yytext;
[-+*/%~<>?=.@]                return *yytext;
"input"                       return tINPUT;

"capacity"                    return tCAPACITY;
"rank"                        return tRANK;
"dims"                        return tDIMS;
"dim"                         return tDIM;
"reshape"                     return tRESHAPE;
"**"                          return tCONTRACTION;

  /* ====================================================================== */
  /* ====[                            COMMENTS                        ]==== */
  /* ====================================================================== */

"//".*$

" /*"                  yy_push_state(X_COMMENT);
<X_COMMENT>"/*"      yy_push_state(X_COMMENT);
<X_COMMENT>"*/"        yy_pop_state();
<X_COMMENT>.|"\n"      ;    /* ignore inside comments */

  /* ====================================================================== */
  /* ====[                          Tipos de dados                    ]==== */
  /* ====[                          Null pointers                     ]==== */
  /* ====[                          Objects                           ]==== */
  /* ====================================================================== */

"auto"                   return tTYPE_AUTO;
"void"                   return tTYPE_VOID;
"int"                    return tTYPE_INT;
"real"                   return tTYPE_REAL;
"string"                 return tTYPE_STRING;
"ptr"                    return tTYPE_POINTER;
"tensor"                 return tTYPE_TENSOR;

"nullptr"                return tNULLPTR;
"objects"                return tOBJECTS;

  /* ====================================================================== */
  /* ====[                         Símbolos globais                   ]==== */
  /* ====================================================================== */

"public"                 return tPUBLIC;
"forward"                return tFORWARD;

  /* ====================================================================== */
  /* ====[                       Instrução condicional                ]==== */
  /* ====================================================================== */

"if"                   return tIF;
"elif"                 return tELIF;
"else"                 return tELSE;

  /* ====================================================================== */
  /* ====[                       Instrução de iteração                ]==== */
  /* ====[                       Instrução de terminação              ]==== */
  /* ====[                       Instrução de continuação             ]==== */
  /* ====================================================================== */

"for"                   return tFOR;
"break"                 return tBREAK;
"return"                return tRETURN;
"continue"              return tCONTINUE;

  /* ====================================================================== */
  /* ====[                       READ & WRITE	                      ]==== */
  /* ====================================================================== */

"writeln"                      return tWRITELN; 
"write"                        return tWRITE;

  /* ====================================================================== */
  /* ====[                       IDENTIFICADORES                      ]==== */
  /* ====================================================================== */

[A-Za-z][A-Za-z0-9_]*  yylval.s = new std::string(yytext); return tIDENTIFIER;

  /* ====================================================================== */
  /* ====[                    Delimitadores e separadores             ]==== */
  /* ====================================================================== */

[#\[\](){};:!,]                return *yytext;

  /* ====================================================================== */
  /* ====[                      Cadeias de caracteres                 ]==== */
  /* ====================================================================== */

"\""                          yy_push_state(X_STRING);
<X_STRING>"\\"                yy_push_state(X_SPECIALSEQ);
<X_STRING>"\""                {
                                yylval.s = new std::string(strlit.str());
                                strlit.str("");
                                yy_pop_state();
                                return tSTRING;
                              }
<X_STRING>\n                  yyerror("Error in string");
<X_STRING>.                   strlit << *yytext;

<X_SPECIALSEQ>n              { strlit << '\n'; yy_pop_state(); }
<X_SPECIALSEQ>r              { strlit << '\r'; yy_pop_state(); }
<X_SPECIALSEQ>t              { strlit << '\t'; yy_pop_state(); }
<X_SPECIALSEQ>"\""           { strlit << '"'; yy_pop_state(); }
<X_SPECIALSEQ>"\\"           { strlit << "\\"; yy_pop_state(); }
<X_SPECIALSEQ>[0-9A-Fa-f]{1,2} {
                                 strlit << (char)(unsigned char)std::stoul(yytext, NULL, 16);
                                 yy_pop_state();
                               }
<X_SPECIALSEQ>0[g-zG-Z0][A-Za-z0-9]* {
                                 strlit << '\0';
                                 yy_pop_state();
                               }
<X_SPECIALSEQ>.			         { strlit << *yytext; yy_pop_state(); }

  /* ====================================================================== */
  /* ====[                         INTEIROS                           ]==== */
  /* ====================================================================== */

[0-9]+                        {  try { 
                                  yylval.i = std::stoi(yytext, nullptr, 10);
                                  return tINTEGER;
                                } catch (std::out_of_range& e) { yyerror("Integer out of range.");}
                              }
0[xX][A-Fa-f0-9]+	          { try { 
                                  yylval.i = std::stoi(yytext, nullptr, 16);
                                  return tINTEGER;
                                } catch (std::out_of_range& e) { yyerror("Integer out of range."); }
                              }

0[xX][0-9a-zA-Z]+           yyerror("Invalid base 16 number.");

  /* ====================================================================== */
  /* ====[                           REAIS                            ]==== */
  /* ====================================================================== */

[0-9]+"."[0-9]+  { try { yylval.d = std::stod(yytext, NULL); 
                         return tREAL; 
                       } catch (std::out_of_range& e) { yyerror("Real out of range."); }
                 }

[0-9]+"."        { try { yylval.d = std::stod(yytext, NULL); 
                         return tREAL; 
                       } catch (std::out_of_range& e) { yyerror("Real out of range."); }
                 }

"."[0-9]+        { try { yylval.d = std::stod(yytext, NULL); 
                         return tREAL; 
                       } catch (std::out_of_range& e) { yyerror("Real out of range."); }
                 }

[0-9]+("."[0-9]+)?[Ee][-+]?[0-9]+  { try { yylval.d = std::stod(yytext, NULL); 
                                           return tREAL; 
                                         } catch (std::out_of_range& e) { yyerror("Real out of range."); }
                                   }

  /* ====================================================================== */
  /* ====[                        OUTROS CHARS                        ]==== */
  /* ====================================================================== */

[-(){}\[\]<>=+*/%;,@~?\^]      return *yytext;

[[:space:]]                    ;
.                              

%%