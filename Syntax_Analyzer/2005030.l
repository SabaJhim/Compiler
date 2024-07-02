%option noyywrap

%x STRINGSTATE
%x SINGLECOMMENT
%x MULTICOMMENTT

%{
#include<iostream>
#include<stdlib.h>
#include<string>
#include<fstream>
#include<vector>
#include "2005030.h"
#include "y.tab.h"

using namespace std;


int lineno=1;
int error_count=0;
int warning_count=0;
string inputS;
string logS;
string comment;
int multistring=0;
int multicomment=0;
int linecount=0;
int cSize=0;

//ofstream outLog("2005030_log.txt");
//ofstream outToken("2005030_token.txt");
//SymbolTable MainObj(10);



extern ofstream outLog;
extern SymbolTable* table;
extern int isPmFunct;
//void yyerror(char*);



%}
%option yylineno

WHITESPACE [ \t\f\r\v]+ 
LETTER [a-zA-Z_]
CHARACTER [!-&\(-\[\]-~]
DIGIT [0-9]
FRACTION \.[0-9]+
EXPONENTIAL E[+,-]?{DIGIT}+
NEWLINE \n
IDENTIFIER [a-zA-Z_]+[a-zA-Z0-9_]*
WHITECHARACTER[ \t\f\r\v!-&\(-~]


REDUNDANT {DIGIT}*(\.{DIGIT}*){2,}[E]*{DIGIT}*
ILL {DIGIT}+E[+,-]?{DIGIT}*{FRACTION}
INVALID_SUFFIX {DIGIT}+{LETTER}+
MULTICHAR \'{WHITECHARACTER}{2,}\'
UNFINISHED_CHAR \'{WHITECHARACTER}
UNRECOGNIZED [^a-zA-Z_0-9\n\"\']

%%


{NEWLINE}	{
	lineno++;
	cSize++;
	
}


if	{
	outLog<<"Line# "<<yylineno<<": Token <IF> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"IF");
	yylval.symbol->setStartLine(yylineno);
	return IF;
	}
for	{
	outLog<<"Line# "<<yylineno<<": Token <FOR> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"FOR");
	yylval.symbol->setStartLine(yylineno);
	return FOR;
	}		
else	{
	outLog<<"Line# "<<yylineno<<": Token <ELSE> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"ELSE");
	yylval.symbol->setStartLine(yylineno);
	return ELSE;
	}
while   {
	outLog<<"Line# "<<yylineno<<": Token <WHILE> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"WHILE");
	yylval.symbol->setStartLine(yylineno);
	return WHILE;
	}
do     {
	outLog<<"Line# "<<yylineno<<": Token <DO> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"DO");
	yylval.symbol->setStartLine(yylineno);
	return DO; 
	}
break  {
	outLog<<"Line# "<<yylineno<<": Token <BREAK> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"BREAK");
	yylval.symbol->setStartLine(yylineno);
	return BREAK;
	}
int    {
	outLog<<"Line# "<<yylineno<<": Token <INT> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"INT");
	yylval.symbol->setStartLine(yylineno);
	return INT;
	}
char   {
	outLog<<"Line# "<<yylineno<<": Token <CHAR> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"CHAR");
	yylval.symbol->setStartLine(yylineno);
	return CHAR;
	}
float  {
	outLog<<"Line# "<<yylineno<<": Token <FLOAT> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"FLOAT");
	yylval.symbol->setStartLine(yylineno);
	return FLOAT;
	}
double {
	outLog<<"Line# "<<yylineno<<": Token <DOUBLE> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"DOUBLE");
	yylval.symbol->setStartLine(yylineno);
	return DOUBLE;
	}
void  {
	outLog<<"Line# "<<yylineno<<": Token <VOID> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"VOID");
	yylval.symbol->setStartLine(yylineno);
	return VOID;
	}
return   {
	outLog<<"Line# "<<yylineno<<": Token <RETURN> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"RETURN");
	yylval.symbol->setStartLine(yylineno);
	return RETURN;
	}
switch     {
	outLog<<"Line# "<<yylineno<<": Token <SWITCH> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"SWITCH");
	yylval.symbol->setStartLine(yylineno);
	return SWITCH;
	}
case   {
	outLog<<"Line# "<<yylineno<<": Token <CASE> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"CASE");
	yylval.symbol->setStartLine(yylineno);
	return CASE;
	}
default      {
	outLog<<"Line# "<<yylineno<<": Token <DEFAULT> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"DEFAULT");
	yylval.symbol->setStartLine(yylineno);
	return DEFAULT;
	}
continue     {
	outLog<<"Line# "<<yylineno<<": Token <CONTINUE> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"CONTINUE");
	yylval.symbol->setStartLine(yylineno);
	return CONTINUE;
	}

println	{
	outLog<<"Line# "<<yylineno<<": Token <PRINTLN> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"PRINTLN");
	yylval.symbol->setStartLine(yylineno);
	return PRINTLN;
	}


"+"		|

"-"		{
			outLog<<"Line# "<<yylineno<<": Token <ADDOP> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"ADDOP");
			yylval.symbol->setStartLine(yylineno);
			return ADDOP;
			
		}

"*"		|

"/"		|

"%"		{
			outLog<<"Line# "<<yylineno<<": Token <MULOP> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"MULOP");
			yylval.symbol->setStartLine(yylineno);
			return MULOP;
                        

}

"++"	{
	outLog<<"Line# "<<yylineno<<": Token <INCOP> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"INCOP");
	yylval.symbol->setStartLine(yylineno);
	return INCOP;
	}	
"--"	{
	outLog<<"Line# "<<yylineno<<": Token <DECOP> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"DECOP");
	yylval.symbol->setStartLine(yylineno);
	return DECOP;
	}
"<"		|
"<="		|
">"		|
">="		|
"=="		|
"!="		{
			outLog<<"Line# "<<yylineno<<": Token <RELOP> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"RELOP");
			yylval.symbol->setStartLine(yylineno);
			return RELOP;
                         


}
	
"="		{
	outLog<<"Line# "<<yylineno<<": Token <ASSIGNOP> Lexeme "<<yytext<<" found"<<endl;
	yylval.symbol=new SymbolInfo(yytext,"ASSIGNOP");
	yylval.symbol->setStartLine(yylineno);
		return ASSIGNOP;
	}

"&&"		|
"||"		{
			outLog<<"Line# "<<yylineno<<": Token <LOGICOP> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"LOGICOP");
			yylval.symbol->setStartLine(yylineno);
			return LOGICOP;

			}

"&"		|
"|"		|
"^"		|
"<<"		|
">>"		{
			outLog<<"Line# "<<yylineno<<": Token <BITOP> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"BITOP");
			yylval.symbol->setStartLine(yylineno);
			return BITOP;
                        
}

"!"		{
		outLog<<"Line# "<<yylineno<<": Token <NOT> Lexeme "<<yytext<<" found"<<endl;
		yylval.symbol=new SymbolInfo(yytext,"NOT");
		yylval.symbol->setStartLine(yylineno);
		return NOT;
	}

"("		{
		outLog<<"Line# "<<yylineno<<": Token <LPAREN> Lexeme "<<yytext<<" found"<<endl;
		yylval.symbol=new SymbolInfo(yytext,"LPAREN");
		yylval.symbol->setStartLine(yylineno);
		return LPAREN;
		}

")"		{
		outLog<<"Line# "<<yylineno<<": Token <RPAREN> Lexeme "<<yytext<<" found"<<endl;
		yylval.symbol=new SymbolInfo(yytext,"RPAREN");
		yylval.symbol->setStartLine(yylineno);
		return RPAREN;
		}

"{"		{
		cSize=0;
		outLog<<"Line# "<<yylineno<<": Token <LCURL> Lexeme "<<yytext<<" found"<<endl;
		yylval.symbol=new SymbolInfo(yytext,"LCURL");
		yylval.symbol->setStartLine(yylineno);
		table->EnterScope();
		
		return LCURL;}

"}"		{ 
		outLog<<"Line# "<<yylineno<<": Token <RCURL> Lexeme "<<yytext<<" found"<<endl;
		yylval.symbol=new SymbolInfo(yytext,"RCURL");
		yylval.symbol->setStartLine(yylineno);
		return RCURL;}

"["		{
		outLog<<"Line# "<<yylineno<<": Token <LSQUARE> Lexeme "<<yytext<<" found"<<endl;
		yylval.symbol=new SymbolInfo(yytext,"LSQUARE");
		yylval.symbol->setStartLine(yylineno);
		return LSQUARE;
		}
"]"		{
			outLog<<"Line# "<<yylineno<<": Token <RSQUARE> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"RSQUARE");
			yylval.symbol->setStartLine(yylineno);
			return RSQUARE;}

","		{
			outLog<<"Line# "<<yylineno<<": Token <COMMA> Lexeme "<<yytext<<" found"<<endl;	
			yylval.symbol=new SymbolInfo(yytext,"COMMA");
			yylval.symbol->setStartLine(yylineno);
			return COMMA;}

";"		{
			outLog<<"Line# "<<yylineno<<": Token <SEMICOLON> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"SEMICOLON");
			yylval.symbol->setStartLine(yylineno);
			return SEMICOLON;}




\'\\n\'		{
			outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\n"<<" found"<<endl;
			yylval.symbol=new SymbolInfo("\n","CONST_CHAR");
			yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;


}
\'\\t\'		{
			outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\t"<<" found"<<endl;	
			yylval.symbol=new SymbolInfo("\t","CONST_CHAR");
			yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;
	                       

}
\'\\a\'		{
			outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\a"<<" found"<<endl;	
			yylval.symbol=new SymbolInfo("\a","CONST_CHAR");
			yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;	
	                        

}
\'\\r\'		{
			outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\r"<<" found"<<endl;
			yylval.symbol=new SymbolInfo("\r","CONST_CHAR");
			yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;

}
\'\\b\'		{
			outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\b"<<" found"<<endl;
			yylval.symbol=new SymbolInfo("\b","CONST_CHAR");
			yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;

}
\'\\v\'		{
			outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\v"<<" found"<<endl;
			yylval.symbol=new SymbolInfo("\v","CONST_CHAR");
			yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;

}
\'\\0\'		{
		outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\0"<<" found"<<endl;
		yylval.symbol=new SymbolInfo("\0","CONST_CHAR");
		yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;}




{DIGIT}*{FRACTION}{EXPONENTIAL}?	{
			outLog<<"Line# "<<yylineno<<": Token <CONST_FLOAT> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"CONST_FLOAT");
			yylval.symbol->setStartLine(yylineno);
			return CONST_FLOAT;
}
{DIGIT}+{EXPONENTIAL}	{
			outLog<<"Line# "<<yylineno<<": Token <CONST_FLOAT> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"CONST_FLOAT");
			yylval.symbol->setStartLine(yylineno);
			return CONST_FLOAT;
}



		
{DIGIT}+ 	{
			outLog<<"Line# "<<yylineno<<": Token <CONST_INT> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"CONST_INT");
			yylval.symbol->setStartLine(yylineno);
			return CONST_INT;}

'{CHARACTER}'		{
			outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<yytext[1]<<" found"<<endl;
			yylval.symbol=new SymbolInfo(strdup(&yytext[1]),"CONST_CHAR");
			yylval.symbol->setStartLine(yylineno);
			return CONST_CHAR;

			}
{IDENTIFIER}	{
			
			outLog<<"Line# "<<yylineno<<": Token <ID> Lexeme "<<yytext<<" found"<<endl;
			yylval.symbol=new SymbolInfo(yytext,"ID");
			yylval.symbol->setStartLine(yylineno);
			return ID;
	
}
	
{WHITESPACE}+	{}

	
{REDUNDANT}	{
	outLog<<"Error at line# "<<yylineno<<": TOO_MANY_DECIMAL_POINTS "<<yytext<<endl;
	error_count++;
}

{ILL}	{
	outLog<<"Error at line# "<<yylineno<<": ILLFORMED_NUMBER "<<yytext<<endl;
	error_count++;
	}
{INVALID_SUFFIX}	{
			outLog<<"Error at line# "<<yylineno<<": INVALID_ID_SUFFIX_NUM_PREFIX "<<yytext<<endl;
			error_count++;
	}
{MULTICHAR}	{
			outLog<<"Error at line# "<<yylineno<<": MULTICHAR_CONST_CHAR "<<yytext<<endl;
			error_count++;
			}

{UNFINISHED_CHAR}	{
		outLog<<"Error at line# "<<yylineno<<": UNFINISHED_CONST_CHAR "<<yytext<<endl;
		error_count++;
	}
''	{
	outLog<<"Error at line# "<<yylineno<<": EMPTY_CONST_CHAR "<<yytext<<endl;
	error_count++;
	}

'\\'	{
	outLog<<"Error at line# "<<yylineno<<": UNFINISHED_CONST_CHAR "<<yytext<<endl;
	error_count++;
	}



{UNRECOGNIZED}	{
	outLog<<"Error at line# "<<yylineno<<": UNRECOGNIZED_CHAR "<<yytext<<endl;
	error_count++;
	}





<INITIAL><<EOF>>		{
	yyterminate();
		
	}

\"	{BEGIN STRINGSTATE; }

<STRINGSTATE>\"		{
		if(multistring==0){
			outLog<<"Line# "<<yylineno<<": Token <SINGLE LINE STRING> Lexeme "<<"\""<<inputS<<"\""<<" found"<<endl;
			
			}
		else{
			outLog<<"Line# "<<yylineno<<": Token <MULTI LINE STRING> Lexeme "<<"\""<<inputS<<"\""<<" found"<<endl;
			
			
		}
		multistring=0;
		inputS="";
		logS="";
		linecount=0;
		BEGIN INITIAL;
}
<STRINGSTATE>\\[\r]?[\n]	{
		inputS+="\\";
		inputS+="\n";
		linecount++;
		lineno++;
		multistring=1;
		
}
<STRINGSTATE>[\r]?[\n]	{
	outLog<<"Error at line# "<<yylineno-1<<": UNFINISHED_STRING "<<"\""<<inputS<<endl;
	error_count++;
	lineno++;
	inputS="";
	logS="";
	BEGIN INITIAL;
	
}
<STRINGSTATE>\\t	{
	inputS+=yytext;
	logS+="\t";
}
<STRINGSTATE>\\a	{
	inputS+=yytext;
	logS+="\a";
}
<STRINGSTATE>\\f	{
	inputS+=yytext;
	logS+="\f";
}
<STRINGSTATE>\\r	{
	inputS+=yytext;
	logS+="\r";
}
<STRINGSTATE>\\b	{
	inputS+=yytext;
	logS+="\b";
}
<STRINGSTATE>\\v	{
	inputS+=yytext;
	logS+="\v";
}
<STRINGSTATE>\\0	{
	inputS+=yytext;
	logS+="\0";
}
<STRINGSTATE>\\\'	{
	inputS+=yytext;
	logS+="\'";
}
<STRINGSTATE>\\\"	{
	inputS+=yytext;
	logS+="\"";
}
<STRINGSTATE>\\\\	{
	inputS+=yytext;
	logS+="\\";
}
<STRINGSTATE>\\n	{
	inputS+=yytext;
	logS+="\n";
}	


<STRINGSTATE>.	{
	inputS+=yytext;
	logS+=yytext;
	
}
<STRINGSTATE><<EOF>> {
	outLog<<"Error at line# "<<yylineno<<": UNFINISHED_STRING "<<"\""<<inputS<<endl;
	error_count++;
	inputS="";
	logS="";
	BEGIN INITIAL;

}

"//" {
	BEGIN SINGLECOMMENT;

}

<SINGLECOMMENT>\\[\r]?[\n]	{
	comment+="\\";
	comment+="\n";
	multicomment=1;
	linecount++;

}
<SINGLECOMMENT>[\r]?[\n]	{
		if(multicomment==0){
	
	outLog<<"Line# "<<yylineno-1<<": Token <SINGLE LINE COMMENT> Lexeme "<<"//"<<comment<<" found"<<endl;

	}
	else{

	outLog<<"Line# "<<yylineno-linecount-1<<": Token <SINGLE LINE COMMENT> Lexeme "<<"//"<<comment<<" found"<<endl;
	
	}
	multicomment=0;
	comment="";
	linecount=0;
	BEGIN INITIAL;
}
<SINGLECOMMENT><<EOF>>	{
	if(multicomment==0){

	outLog<<"Line# "<<yylineno<<": Token <SINGLE LINE COMMENT> Lexeme "<<"//"<<comment<<" found"<<endl;
	}
	else{

	outLog<<"Line# "<<yylineno-linecount<<": Token <SINGLE LINE COMMENT> Lexeme "<<"//"<<comment<<" found"<<endl;	
	}

	multicomment=0;
	comment="";
	BEGIN INITIAL;
}



<SINGLECOMMENT>.	{
	
	comment+=yytext;
	
}

"/*"	{
	BEGIN MULTICOMMENTT;
}
<MULTICOMMENTT>"*/"	{
	outLog<<"Line# "<<yylineno-linecount<<": Token <MULTI LINE COMMENT> Lexeme "<<"/*"<<comment<<"*/"<<" found"<<endl;
	multicomment=0;
	comment="";
	linecount=0;
	BEGIN INITIAL;
}
<MULTICOMMENTT>[\n]	{
	comment+="\n";
	multicomment=1;
	
	
}
<MULTICOMMENTT><<EOF>>	{
	outLog<<"Error at line# "<<yylineno<<": UNFINISHED_COMMENT "<<"/*"<<comment<<endl;
	error_count++;
	BEGIN INITIAL;

}
<MULTICOMMENTT>.	{
	comment+=yytext;
	
}
%%





			




