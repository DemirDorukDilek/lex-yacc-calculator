%{
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

int yylex();
void yyerror(const char *s);

int err_flag=0;
%}

%union {
    double fval;
}

%token PLUS MINUS TIMES DIVIDE LPAREN RPAREN POW
%token <fval> NUMBER

%left PLUS MINUS
%left TIMES DIVIDE
%right POW

%type <fval> expr

%%

run:

    | run statement
    ;

statement:
    '\n'                { err_flag = 0; }
    | expr '\n'         {
        if (!err_flag)
            printf("Ans: %lf\n", $1);
        err_flag = 0;
    }
    ;

expr:
    expr PLUS expr       { $$ = $1 + $3; }
    | expr MINUS expr    { $$ = $1 - $3; }
    | expr TIMES expr    { $$ = $1 * $3; }
    | expr DIVIDE expr   { 
        if ($3 == 0) { 
            yyerror("DIVIDE by 0 exception"); 
            $$ = 0; 
        } else {
            $$ = $1 / $3; 
        }
    }
    | expr POW expr      {
        $$ = pow($1, $3);
    }
    | LPAREN expr RPAREN { $$ = $2; }
    | NUMBER              { $$ = $1; }
    ;

%%
void yyerror(const char *s) {
    printf("Hata: %s\n", s);
    err_flag = 1;
}

int main() {
    printf("\nctrl+c to exit, enter statement: \n");
    yyparse();
    return err_flag;
}
