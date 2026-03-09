%{
	#include "tree.h"
	#include <stdio.h>
	int yylex();
	void yyerror(char* message);
	extern int ln, col;
	int SYNTAX_ERROR = 0;
	Node *racine = NULL;
%}

%union {
	Node *node;
}

%token POINT LPAREN RPAREN LBRACES RBRACES SEMICOL COMMA EGAL EXCL TYPE IDENT VOID IF STRUCT ELSE WHILE RETURN OR AND EQ ORDER ADDSUB DIVSTAR NUM CHARACTER

%type <node> Prog AllType DeclVars Declarateurs DeclFoncts DeclFonct EnTeteFonct Parametres ListTypVar Corps SuiteInstr Structure ListChamp Champ LValue Instr Exp TB FB M E T F Arguments ListExp

%precedence IF_WITHOUT_ELSE
%precedence ELSE

%%
Prog:  DeclVars DeclFoncts                                                      { 
																					$$ = makeNode(Prog);
																					if ($1) addChild($$, $1);
																					if ($2) addChild($$, $2);
																					racine = $$;
																				}
	;
AllType:
	   TYPE																		{
																					$$ = makeNode(type);
																				}
	|  STRUCT IDENT																{
																					$$ = makeNode(structt);
																					addChild($$, makeNode(ident));
	   																			}
	;
DeclVars:
	   DeclVars AllType Declarateurs SEMICOL									{
																					Node *declvars = makeNode(DeclVars);
																					addChild(declvars, $2);
																					addChild(declvars, $3);
																					if ($1) {
																						$$ = $1;
																						addSibling($1, declvars);
																					} else {
																						$$ = declvars;
																					}
																				}
	|  DeclVars Structure														{ 
																					if ($1) {
																						$$ = $1;
																						addSibling($1, $2);
																					} else {
																						$$ = $2;
																					}
																				}
	|																			{ 
																					$$ = NULL;
																				}
	;
Declarateurs:
	   Declarateurs COMMA IDENT													{ 
																					if ($1) {
																						addChild($1, makeNode(ident));
																						$$ = $1;
																					} else {
																						$$ = makeNode(Declarateurs);
																						addChild($$, makeNode(ident));
																					}
																				}
	|  IDENT																	{ 
																					$$ = makeNode(Declarateurs);
																					addChild($$, makeNode(ident));
																				}
	;
DeclFoncts:
	   DeclFoncts DeclFonct														{ 
																					$$ = $1;
																					addChild($$, $2);
																				}
	|  DeclFonct																{ 
																					$$ = makeNode(DeclFoncts);
																					addChild($$, $1);
																				}
	;
DeclFonct:
	   EnTeteFonct Corps														{ 
																					Node *declfonct = makeNode(DeclFonct);
																					addChild(declfonct, $1);
																					addChild(declfonct, $2);
																					$$ = declfonct;
																				}
	;
EnTeteFonct:
	   AllType IDENT LPAREN Parametres RPAREN									{ 
																					Node *entetefonct = makeNode(EnTeteFonct);
																					addChild(entetefonct, $1);
																					addChild(entetefonct, makeNode(ident));
																					addChild(entetefonct, $4);
																					$$ = entetefonct;
																				}
	|  VOID IDENT LPAREN Parametres RPAREN										{ 
																					Node *entetefonct = makeNode(EnTeteFonct);
																					addChild(entetefonct, makeNode(type));
																					addChild(entetefonct, makeNode(ident));
																					addChild(entetefonct, $4);
																					$$ = entetefonct;
																				}
	;
Parametres:
	   VOID																		{ 
																					$$ = makeNode(Parametres);
																					addChild($$, makeNode(type));
																				}
	|  ListTypVar																{ 
																					$$ = $1; 
																				}
	;
ListTypVar:
	   ListTypVar COMMA AllType IDENT											{ 
																					Node *listtypvar = makeNode(ListTypVar);
																					addChild(listtypvar, $3);
																					addChild(listtypvar, makeNode(ident));
																					if ($1) {
																						$$ = $1;
																						addSibling($1, listtypvar);
																					} else {
																						$$ = listtypvar;
																					}
																				}
	|  AllType IDENT															{ 
																					Node *listtypvar = makeNode(ListTypVar);
																					addChild(listtypvar, $1);
																					addChild(listtypvar, makeNode(ident));
																					$$ = listtypvar;
																				}
	;
Corps: LBRACES DeclVars SuiteInstr RBRACES										{
																					Node *corps = makeNode(Corps);
																					if ($2) addChild(corps, $2);
																					if ($3) addChild(corps, $3);
																					$$ = corps;
																				}
	;
SuiteInstr:
	   SuiteInstr Instr															{ 
																					if ($1) {
																						$$ = $1;
																						addChild($1, $2);
																					} else {
																						$$ = makeNode(SuiteInstr);
																						addChild($$, $2);
																					}
																				}
	|																			{ 
																					$$ = NULL;
																				}
	;
Structure:
		STRUCT IDENT LBRACES ListChamp RBRACES SEMICOL							{
																					Node *structure = makeNode(Structure);
																					addChild(structure, makeNode(ident));
																					addChild(structure, $4);
																					$$ = structure;
																				}
	;
ListChamp:
	   Champ ListChamp															{ 
																					addSibling($1, $2);
																					$$ = $1;
																				}
	|  Champ																	{
																					$$ = $1;
																				}
	;
Champ: AllType Declarateurs SEMICOL												{
																					Node *champ = makeNode(Champ);
																					addChild(champ, $1);
																					addChild(champ, $2);
																					$$ = champ;
																				}
	;
LValue: 
	   IDENT																	{
																					$$ = makeNode(ident);
																				}
	|  LValue POINT IDENT														{ 
																					Node *lvalue = makeNode(LValue);
																					addChild(lvalue, $1);
																					addChild(lvalue, makeNode(point));
																					addChild(lvalue, makeNode(ident));
																					$$ = lvalue;
																				}
	;
Instr:
	   LValue EGAL Exp SEMICOL													{ 
																					Node *instr = makeNode(Instr);
																					addChild(instr, $1);
																					addChild(instr, $3);
																					$$ = instr;
																				}
	|  IF LPAREN Exp RPAREN Instr %prec IF_WITHOUT_ELSE							{ 
																					Node *instr = makeNode(Instr);
																					addChild(instr, $3);
																					addChild(instr, $5);
																					$$ = instr;
																				}
	|  IF LPAREN Exp RPAREN Instr ELSE Instr									{ 
																					Node *instr = makeNode(Instr);
																					addChild(instr, $3);
																					addChild(instr, $5);
																					addChild(instr, $7);
																					$$ = instr;
																				}
	|  WHILE LPAREN Exp RPAREN Instr											{ 
																					Node *instr = makeNode(Instr);
																					addChild(instr, $3);
																					addChild(instr, $5);
																					$$ = instr;
																				}
	|  IDENT LPAREN Arguments  RPAREN SEMICOL									{ 
																					Node *instr = makeNode(Instr);
																					addChild(instr, makeNode(ident));
																					if ($3) addChild(instr, $3);
																					$$ = instr;
																				}
	|  RETURN Exp SEMICOL														{ 
																					Node *instr = makeNode(Instr);
																					addChild(instr, $2);
																					$$ = instr;
																				}
	|  RETURN SEMICOL															{ 
																					$$ = makeNode(Instr);
																				}
	|  LBRACES SuiteInstr RBRACES												{ 
																					Node *instr = makeNode(Instr);
																					if ($2) addChild(instr, $2);
																					$$ = instr;
																				}
	|  SEMICOL																	{ 
																					$$ = makeNode(Instr);
																				}
	;
Exp :  Exp OR TB																{ 
																					Node *node_or = makeNode(or);
																					addChild(node_or, $1);
																					addChild(node_or, $3);
																					$$ = node_or;
																				}
	|  TB																		{ 
																					$$ = $1;
																				}
	;
TB  :  TB AND FB																{ 
																					Node *node_and = makeNode(and);
																					addChild(node_and, $1);
																					addChild(node_and, $3);
																					$$ = node_and;
																				}
	|  FB																		{ 
																					$$ = $1;
																				}
	;
FB  :  FB EQ M																	{ 
																					Node *node_eq = makeNode(eq);
																					addChild(node_eq, $1);
																					addChild(node_eq, $3);
																					$$ = node_eq;
																				}
	|  M																		{ 
																					$$ = $1;
																				}
	;
M   :  M ORDER E																{ 
																					Node *node_order = makeNode(order);
																					addChild(node_order, $1);
																					addChild(node_order, $3);
																					$$ = node_order;
																				}
	|  E																		{ 
																					$$ = $1;
																				}
	;
E   :  E ADDSUB T																{ 
																					Node *node_addsub = makeNode(addsub);
																					addChild(node_addsub, $1);
																					addChild(node_addsub, $3);
																					$$ = node_addsub;
																				}
	|  T																		{ 
																					$$ = $1;
																				}
	;    
T   :  T DIVSTAR F 																{ 
																					Node *node_divstar = makeNode(divstar);
																					addChild(node_divstar, $1);
																					addChild(node_divstar, $3);
																					$$ = node_divstar;
																				}
	|  F																		{ 
																					$$ = $1;
																				}
	;
F   :  ADDSUB F																	{ 
																					Node *node_addsub = makeNode(addsub);
																					addChild(node_addsub, $2);
																					$$ = node_addsub;
																				}
	|  EXCL F																	{ 
																					Node *exclamation = makeNode(excl);
																					addChild(exclamation, $2);
																					$$ = exclamation;
																				}
	|  LPAREN Exp RPAREN														{ 
																					$$ = $2;
																				}
	|  NUM																		{ 
																					$$ = makeNode(num);
																				}
	|  CHARACTER																{ 
																					$$ = makeNode(character);
																				}
	|  LValue																	{
																					$$ = $1;
																				}
	|  IDENT LPAREN Arguments  RPAREN											{ 
																					Node *f = makeNode(F);
																					addChild(f, makeNode(ident));
																					if ($3) addChild(f, $3);
																					$$ = f;
																				}
	;
Arguments:
	   ListExp																	{ 
																					$$ = $1;
																				}
	|																			{ 
																					$$ = NULL;
																				}
	;
ListExp:
	   ListExp COMMA Exp														{ 
																					addChild($1, $3);
																					$$ = $1;
																				}
	|  Exp																		{ 
																					$$ = makeNode(ListExp);
																					addChild($$, $1);
																				}
	;
%%

void yyerror(char *message) {
	SYNTAX_ERROR = 1;
	fprintf(stderr, "Syntax error: %s at line: %d and column: %d\n", message, ln, col);
}
