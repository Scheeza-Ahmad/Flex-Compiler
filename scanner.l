%{
#include <stdio.h>
#include <stdlib.h>

int line_no = 1;
FILE *token_file;
FILE *error_file;
%}

%option noyywrap

%%

[ \t\r]+    { /* Ignored Whitespaces */ }
\n          { line_no++; }
"//"[^\n]* { /* Ignore comments */ }

"shuru"|"khatam"|"agar"|"warna"|"jabtak"|"int"|"float"|"bool"|"true"|"false"|"func"|"return" {
    fprintf(stdout, "Line %d: KEYWORD -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: KEYWORD -> %s\n", line_no, yytext);
}

"print$"|"@loop"|"go#back" {
    fprintf(stdout, "Line %d: SYMBOL_KEYWORD -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: SYMBOL_KEYWORD -> %s\n", line_no, yytext);
}

"**>"|"%%="|"+"|"-"|"*"|"/"|"="|"<"|">"|"=="|"!=" {
    fprintf(stdout, "Line %d: OPERATOR -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: OPERATOR -> %s\n", line_no, yytext);
}

";"|","|"("|")"|"{"|"}" {
    fprintf(stdout, "Line %d: PUNCTUATION -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: PUNCTUATION -> %s\n", line_no, yytext);
}

[0-9]+(\.[0-9]+)?[eE][+-]?[0-9]+ {
    fprintf(stdout, "Line %d: EXPONENTIAL_NUMBER -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: EXPONENTIAL_NUMBER -> %s\n", line_no, yytext);
}

0[bB][01]+ {
    fprintf(stdout, "Line %d: BINARY_NUMBER -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: BINARY_NUMBER -> %s\n", line_no, yytext);
}

[0-9]+(\.[0-9]+)? {
    fprintf(stdout, "Line %d: NUMBER -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: NUMBER -> %s\n", line_no, yytext);
}

0[xX][0-9a-fA-F]+ {
    fprintf(error_file, "Line %d: ERROR -> Hexadecimal Number Not Allowed (R is Odd) -> %s\n", line_no, yytext);
}

0[bB][0-9a-fA-F]+ {
    fprintf(error_file, "Line %d: ERROR -> Invalid Binary Number -> %s\n", line_no, yytext);
}

[sS][a-zA-Z0-9_]*[dD] {
    fprintf(stdout, "Line %d: IDENTIFIER -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: IDENTIFIER -> %s\n", line_no, yytext);
}

[a-zA-Z_][a-zA-Z0-9_]* {
    fprintf(error_file, "Line %d: ERROR -> Invalid Identifier Format (Must start with S and end with d) -> %s\n", line_no, yytext);
}

\"[sS]([^\"\n\\]|\\.)*\" {
    fprintf(stdout, "Line %d: STRING -> %s\n", line_no, yytext);
    fprintf(token_file, "Line %d: STRING -> %s\n", line_no, yytext);
}

\"([^\"\n\\]|\\.)*\" {
    fprintf(error_file, "Line %d: ERROR -> Invalid String Format (Must start with 'S'/'s') -> %s\n", line_no, yytext);
}

\"([^\"\n\\]|\\.)* {
    fprintf(error_file, "Line %d: ERROR -> Unterminated String -> %s\n", line_no, yytext);
}

. {
    fprintf(error_file, "Line %d: ERROR -> Unknown Symbol -> %s\n", line_no, yytext);
}

%%

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            printf("Error opening file!\n");
            return 1;
        }
    } else {
        printf("Please provide an input file.\n");
        return 1;
    }
    
    token_file = fopen("tokens.txt", "w");
    error_file = fopen("errors.txt", "w");
    
    yylex();
    
    fclose(token_file);
    fclose(error_file);
    printf("\nLexical Analysis Complete! Check tokens.txt and errors.txt\n");
    return 0;
}