/* CMSC 430 Compiler Theory and Design
    Aaron Selden
   Project 4 Skeleton
   UMGC CITE
   Summer 2023
   
   Project 4 Parser with semantic actions for static semantic errors */

%{
#include <string>
#include <vector>
#include <map>

using namespace std;

#include "types.h"
#include "listing.h"
#include "symbols.h"

int yylex();
Types find(Symbols<Types>& table, CharPtr identifier, string tableName);
void yyerror(const char* message);

Symbols<Types> scalars;
Symbols<Types> lists;

%}

%define parse.error verbose

%union {
	CharPtr iden;
	Types type;
}

%token <iden> IDENTIFIER INT_LITERAL CHAR_LITERAL

%token ADDOP MULOP RELOP ANDOP ARROW

%token OTHERS

%token LIST OF
%token ELSIF ENDFOLD ENDIF FOLD IF LEFT REAL RIGHT THEN
%token OROP NOTOP REMOP EXPOP NEGOP
%token HEX_LITERAL REAL_LITERAL

%token BEGIN_ CHARACTER ELSE END ENDSWITCH FUNCTION INTEGER IS

%token RETURNS SWITCH WHEN CASE


%type <type> function function_header
%type <type> optional_variable variable
%type <type> list expressions
%type <type> body statement_ statement
%type <type> cases case
%type <type> elsif_list else_part
%type <type> opt_parameters parameters parameters_tail parameter
%type <type> direction operator opt_others list_choice
%type <type> expression or_expression and_expression
%type <type> not_expression relation add_expression
%type <type> mul_expression exp_expression unary_expression primary
%type <type> type
%%

function:	
	function_header optional_variable body {checkAssignment($1, $3, "Function Return");};
	
		
function_header:	
	FUNCTION IDENTIFIER opt_parameters RETURNS type ';' {$$ = $5;}|
    error ';' {$$ = MISMATCH;};

type:
	INTEGER {$$ = INT_TYPE;} |
    REAL    {$$ = REAL_TYPE;} |
	CHARACTER {$$ = CHAR_TYPE; };
	
optional_variable:
	variable optional_variable {$$ = $1;}|
	%empty {$$ = MISMATCH; };
    
variable:	
	IDENTIFIER ':' type IS statement ';' {checkAssignment($3, $5, "Variable Initialization"); Types temp; 
        if (scalars.find($1, temp))
        appendError(GENERAL_SEMANTIC, "Duplicate scalar " + string($1));
        else 
        (scalars.insert)($1, $3);} |
	IDENTIFIER ':' LIST OF type IS list ';' {checkAssignment($5, $7, "List type does not match element types"); Types temp; 
        if (lists.find($1, temp))
        appendError(GENERAL_SEMANTIC, "Duplicate list " + string($1));
        else 
        lists.insert($1, $5);} ;

list:
	'(' expressions ')' {$$ = $2;} ;

expressions:
	expressions ',' expression {$$ = checkListElements($1, $3);} | 
	expression {$$ = $1;};

body:
	BEGIN_ statement_ END ';' {$$ = $2;} ;
    
statement_:
	statement ';' |
	error ';' {$$ = MISMATCH; yyerrok;} ;
	
statement:
     expression |
     WHEN expression ',' expression ':' expression
         { $$ = checkWhen($4, $6); } |
     IF expression THEN statement_ elsif_list else_part ENDIF
         { $$ = checkIf($2, $4, $5, $6); } |
     FOLD direction operator list_choice ENDFOLD
         { $$ = checkFold($2, $3, $4); } |
     SWITCH expression IS cases opt_others ENDSWITCH
         { $$ = checkSwitch($2, $4, $5); } ;

cases:
	cases case {$$ = checkCases($1, $2);} |
	case {$$ = $1;} ;
	
case:
	CASE expression ARROW statement ';' {$$ = $4;} ; 

opt_parameters:
    parameters {$$ = $1;}
   | %empty {$$ = NONE;}
   ;

parameters:
    parameter parameters_tail {$$ = $1;} 
   ;

parameters_tail:
    ',' parameter parameters_tail {$$ = $2;}
   | %empty {$$ = NONE;}
   ;

parameter:
    IDENTIFIER ':' type {$$ = $3;}
   ;
 
direction:
    LEFT {$$ = INT_TYPE;}
   | RIGHT {$$ = INT_TYPE;}
   ;

operator:
    ADDOP {$$ = INT_TYPE;}
   | MULOP {$$ = INT_TYPE;}
   ;

opt_others:
    OTHERS ARROW statement ';' {$$ = $3;}
   | %empty {$$ = NONE; }
   ;
   
list_choice:
    list {$$ = $1;}
   | IDENTIFIER {$$ = find(lists, $1, "List");}
   ;
    
elsif_list:
    %empty  {$$ = NONE;}
   | ELSIF expression THEN statement_ elsif_list {$$ = checkIf($2, $4, $5, NONE);}
   | ELSIF error THEN statement_ elsif_list     {$$ = MISMATCH; yyerrok;}
   ;

else_part:
    %empty {$$ = NONE;}
   | ELSE statement_ {$$ = $2;}
   ;

expression:
     or_expression
     ;
 
 or_expression:
     and_expression
   | or_expression OROP and_expression
   ;
 
 and_expression:
     not_expression
   | and_expression ANDOP not_expression
   ;
 
 not_expression:
     relation   {$$ = $1;}
   | NOTOP not_expression {$$ = $2;}
   ;
 
 relation:
     add_expression {$$ = $1;}
   | add_expression RELOP add_expression {$$ = checkRelation($1, $3);}
   ;
 
 add_expression:
     mul_expression {$$ = $1;}
   | add_expression ADDOP mul_expression {$$ = checkArithmetic($1, $3);}
   ;
 
 mul_expression:
     exp_expression {$$ = $1;}
   | mul_expression MULOP exp_expression {$$ = checkArithmetic($1, $3);}
   | mul_expression REMOP exp_expression {$$ = checkRemainder($1, $3);}
   ;
 
 exp_expression:
     unary_expression {$$ = $1;}
   | unary_expression EXPOP exp_expression {$$ = checkArithmetic($1, $3);}
   ;
 
 unary_expression:
     primary {$$ = $1;}
   | NEGOP unary_expression {$$ = checkArithmetic($2, $2);}
   ;

primary:
	'(' expression ')' {$$ = $2;} |
	INT_LITERAL  {$$ = INT_TYPE; }| 
	CHAR_LITERAL {$$ = CHAR_TYPE; } |
    REAL_LITERAL {$$ = REAL_TYPE; }|
    HEX_LITERAL  {$$ = INT_TYPE;} |
	IDENTIFIER '(' expression ')' {$$ = checkSubscript(find(lists, $1, "List"), $3);} 
                 |
	IDENTIFIER  {$$ = find(scalars, $1, "Scalar");} ;

%%

Types find(Symbols<Types>& table, CharPtr identifier, string tableName) {
	Types type;
	if (!table.find(identifier, type)) {
		appendError(UNDECLARED, tableName + " " + identifier);
		return MISMATCH;
	}
	return type;
}

void yyerror(const char* message) {
	appendError(SYNTAX, message);
}

int main(int argc, char *argv[]) {
	firstLine();
	yyparse();
	lastLine();
	return 0;
} 
