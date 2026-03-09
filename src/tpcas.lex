%{
    #include "tree.h"
	#include "tpcas.tab.h"
	int LEXICAL_ERROR = 0;
    int ln = 1;
    int col = 1;
	void lexical_error(void);
%}

%option noinput
%option nounput
%option noyywrap
%x COMM

%%

"."								{ col += yyleng; 
								  return POINT; }
";"								{ col += yyleng; 
								  return SEMICOL; }
","								{ col += yyleng; 
								  return COMMA; }
"="								{ col += yyleng; 
								  return EGAL; }
"!" 							{ col += yyleng; 
								  return EXCL; }
"}"								{ col += yyleng; 
								  return RBRACES; }
"{"								{ col += yyleng; 
								  return LBRACES; }
"("								{ col += yyleng; 
								  return LPAREN; }
")"								{ col += yyleng; 
								  return RPAREN; }
if                      		{ col += yyleng; 
								  return IF; }
else                    		{ col += yyleng; 
								  return ELSE; }
while                   		{ col += yyleng; 
								  return WHILE; }
return                  		{ col += yyleng; 
								  return RETURN; }
"void"                  		{ col += yyleng; 
								  return VOID; }
"struct"						{ col += yyleng; 
								  return STRUCT; }
"char"|"int"            		{ col += yyleng; 
								  return TYPE; }
"&&"                    		{ col += yyleng; 
								  return AND; }
"||"                    		{ col += yyleng; 
								  return OR; }
"<"|"<="|">"|">="       		{ col += yyleng; 
								  return ORDER; }
"=="|"!="               		{ col += yyleng; 
								  return EQ; }
"+"|"-"                 		{ col += yyleng; 
								  return ADDSUB; }
"*"|"/"|"%"             		{ col += yyleng; 
								  return DIVSTAR; }
\'(\\[nt'\\]|[^\\'])\' 			{ col += yyleng; 
								  return CHARACTER; }
[0-9]+                  		{ col += yyleng; 
								  return NUM; }
[a-zA-Z_][a-zA-Z_0-9]*  		{ col += yyleng; 
								  return IDENT; }
\n                      		{ ln++; 
								  col = 1; }
\r								{ }
[ \t]+                  		{ for (int i = 0; i < yyleng; i++) {
									if (yytext[i] == '\t')
										col += 4;
									else
										col++;
								}
								}
"//".*                  		{ col += yyleng; }
"/*"                    		{ BEGIN COMM; 
								  col += 2; }
<COMM>"*/"              		{ col += 2; 
								  BEGIN INITIAL; }
<COMM>\n              			{ ln++; 
								  col = 1; }
<COMM>\r						{ }
<COMM>.                 		{ col++; }
. 								{ lexical_error(); 
								  exit(1);
								}
%%

void lexical_error(void) {
	LEXICAL_ERROR = 1;
	fprintf(stderr, "Lexical error at ln %d, col %d: unexpected character '%s'\n",ln, col, yytext);
}