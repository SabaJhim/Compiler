%option noyywrap

%x STRINGSTATE
%x SINGLECOMMENT
%x MULTICOMMENTT

%{
#include<iostream>
#include<string>
#include<fstream>
#include "2005030.h"


int lineno=1;
int error_count=0;
int warning_count=0;
ofstream outLog("2005030_log.txt");
ofstream outToken("2005030_token.txt");
SymbolTable MainObj(10);

string inputS;
string logS;
string comment;
int multistring=0;
int multicomment=0;
int linecount=0;
int indent=0;
int tabCount=0;
bool newflag;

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
UNFINISHED_CHAR \'{WHITECHARACTER}+
UNRECOGNIZED [^a-zA-Z_0-9\n\"\']

%%

{NEWLINE}[\t]*	 {
	 tabCount=yyleng-1;
	 newflag=true;
	}

{NEWLINE}[\t]*[ ]+[\t]*	{
	outLog<<"Line# "<<yylineno<<": Warning, tab requrired but got space."<<endl;
	warning_count++;
}


if	{		
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
			warning_count++;
						}
				newflag=false;
			}
	
			outToken<<"<IF, if>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <IF> Lexeme "<<yytext<<" found"<<endl;
	
		}
for	{		
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
		
			outToken<<"<FOR, for>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <FOR> Lexeme "<<yytext<<" found"<<endl;
		}
		
else	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
			
			outToken<<"<ELSE, else>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <ELSE> Lexeme "<<yytext<<" found"<<endl;

		}
while   {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        	
			outToken<<"<WHILE, while>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <WHILE> Lexeme "<<yytext<<" found"<<endl;


                }
do     {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<DO, do>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <DO> Lexeme "<<yytext<<" found"<<endl;


                }
break  {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<BREAK, break>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <BREAK> Lexeme "<<yytext<<" found"<<endl;


}
int    {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        			
			outToken<<"<INT, int>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <INT> Lexeme "<<yytext<<" found"<<endl;

}
char   {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<CHAR, char>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <CHAR> Lexeme "<<yytext<<" found"<<endl;

}
float  {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<FLOAT, float>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <FLOAT> Lexeme "<<yytext<<" found"<<endl;

}
double       {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        			
			outToken<<"<DOUBLE, double>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <DOUBLE> Lexeme "<<yytext<<" found"<<endl;

}
void  {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<VOID, void>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <VOID> Lexeme "<<yytext<<" found"<<endl;

}
return        {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        			
			outToken<<"<RETURN, return>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <RETURN> Lexeme "<<yytext<<" found"<<endl;

}
switch        {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<SWITCH, switch>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <SWITCH> Lexeme "<<yytext<<" found"<<endl;

}
case   {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<CASE, case>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <CASE> Lexeme "<<yytext<<" found"<<endl;

}
default      {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        			
			outToken<<"<DEFAULT, default>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <DEFAULT> Lexeme "<<yytext<<" found"<<endl;

}
continue     {
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
        		
			outToken<<"<CONTINUE, continue>"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <CONTINUE> Lexeme "<<yytext<<" found"<<endl;

}

"+"		|

"-"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
			
			outToken<<"<ADDOP, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <ADDOP> Lexeme "<<yytext<<" found"<<endl;
			
		}

"*"		|

"/"		|

"%"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<MULOP, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <MULOP> Lexeme "<<yytext<<" found"<<endl;

}

"++"		|
"--"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                      
			outToken<<"<INCOP, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <INCOP> Lexeme "<<yytext<<" found"<<endl;

}
"<"		|
"<="		|
">"		|
">="		|
"=="		|
"!="		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                         
			outToken<<"<RELOP, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <RELOP> Lexeme "<<yytext<<" found"<<endl;

}
	
"="		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<ASSIGNOP, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <ASSIGNOP> Lexeme "<<yytext<<" found"<<endl;
}

"&&"		|
"||"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<LOGICOP, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <LOGICOP> Lexeme "<<yytext<<" found"<<endl;
}

"&"		|
"|"		|
"^"		|
"<<"		|
">>"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<BITOP, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <BITOP> Lexeme "<<yytext<<" found"<<endl;
}

"!"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                       
				outToken<<"<NOT, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <NOT> Lexeme "<<yytext<<" found"<<endl;
}

"("		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<LPAREN, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <LPAREN> Lexeme "<<yytext<<" found"<<endl;

}

")"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<RPAREN, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <RPAREN> Lexeme "<<yytext<<" found"<<endl;
}

"{"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                       
			outToken<<"<LCURL, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <LCURL> Lexeme "<<yytext<<" found"<<endl;
			indent++;
			 MainObj.EnterScope();

}
"}"		{
			if(newflag==true){
				cout<<"indent"<<indent<<"tabCount"<<tabCount<<endl;
				if(indent-1!=tabCount){
					cout<<"not equal"<<endl;
					outLog<<"Line# "<<yylineno<<": warning, "<<indent-1<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
					warning_count++;
				}
				newflag=false;
			}
                       
			outToken<<"<RCURL, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <RCURL> Lexeme "<<yytext<<" found"<<endl;
			indent--;
			 MainObj.ExitScope();
}

"["		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                      
			outToken<<"<LSQUARE, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <LSQUARE> Lexeme "<<yytext<<" found"<<endl;
}
"]"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                      
			outToken<<"<RSQUARE, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <RSQUARE> Lexeme "<<yytext<<" found"<<endl;
}

","		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<COMMA, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <COMMA> Lexeme "<<yytext<<" found"<<endl;
}
";"		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
                        
			outToken<<"<SEMICOLON, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <SEMICOLON> Lexeme "<<yytext<<" found"<<endl;
}




\'\\n\'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	                       
				outToken<<"<CONST_CHAR, "<<"\n"<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\n"<<" found"<<endl;

}
\'\\t\'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	                       
				outToken<<"<CONST_CHAR, "<<"\t"<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\t"<<" found"<<endl;

}
\'\\a\'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	                        
				outToken<<"<CONST_CHAR, "<<"\a"<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\a"<<" found"<<endl;

}
\'\\r\'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	                       
				outToken<<"<CONST_CHAR, "<<"\r"<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\r"<<" found"<<endl;

}
\'\\b\'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	                    
				outToken<<"<CONST_CHAR, "<<"\b"<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\b"<<" found"<<endl;

}
\'\\v\'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	                        
				outToken<<"<CONST_CHAR, "<<"\v"<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\v"<<" found"<<endl;

}
\'\\0\'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	                       
				outToken<<"<CONST_CHAR, "<<"\0"<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<"\0"<<" found"<<endl;

}
[+,-]{DIGIT}*{FRACTION}{EXPONENTIAL}?	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
				
				outToken<<"<CONST_FLOAT, "<<yytext+1<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_FLOAT> Lexeme "<<yytext+1<<" found"<<endl;
}

{DIGIT}*{FRACTION}{EXPONENTIAL}?	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
				
				outToken<<"<CONST_FLOAT, "<<yytext<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_FLOAT> Lexeme "<<yytext<<" found"<<endl;
}
[+,-]{DIGIT}+{EXPONENTIAL}	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
				
				outToken<<"<CONST_FLOAT, "<<yytext+1<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_FLOAT> Lexeme "<<yytext+1<<" found"<<endl;
}

{DIGIT}+{EXPONENTIAL}	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
				
				outToken<<"<CONST_FLOAT, "<<yytext<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_FLOAT> Lexeme "<<yytext<<" found"<<endl;
}

		
[-,+]{DIGIT}+ 	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
				
				outToken<<"<CONST_INT, "<<yytext+1<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_INT> Lexeme "<<yytext+1<<" found"<<endl;

			}
{DIGIT}+ 		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
				
				outToken<<"<CONST_INT, "<<yytext<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_INT> Lexeme "<<yytext<<" found"<<endl;

			}
'{CHARACTER}'		{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
				
				outToken<<"<CONST_CHAR, "<<yytext[1]<<">"<<endl;
				outLog<<"Line# "<<yylineno<<": Token <CONST_CHAR> Lexeme "<<yytext[1]<<" found"<<endl;

			}
{IDENTIFIER}	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
			outToken<<"<ID, "<<yytext<<">"<<endl;
			outLog<<"Line# "<<yylineno<<": Token <ID> Lexeme "<<yytext<<" found"<<endl;
			bool state= MainObj.Insert(yytext,"ID");
			if (state==true){
			 MainObj.printAllScope(outLog);
			}
			else{
				outLog<<"\t"<<yytext<<" already exists in the current ScopeTable"<<endl;
			}
	
}
	
{WHITESPACE}+	{}

	
{REDUNDANT}	{
	if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}

	outLog<<"Error at line# "<<yylineno<<": TOO_MANY_DECIMAL_POINTS "<<yytext<<endl;
	error_count++;
}

{ILL}	{
	if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	outLog<<"Error at line# "<<yylineno<<": ILLFORMED_NUMBER "<<yytext<<endl;
	error_count++;

}
{INVALID_SUFFIX}	{
	if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	outLog<<"Error at line# "<<yylineno<<": INVALID_ID_SUFFIX_NUM_PREFIX "<<yytext<<endl;
	error_count++;

}
{MULTICHAR}	{
	if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	outLog<<"Error at line# "<<yylineno<<": MULTICHAR_CONST_CHAR "<<yytext<<endl;
	error_count++;
}

{UNFINISHED_CHAR}	{
	if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
		outLog<<"Error at line# "<<yylineno<<": UNFINISHED_CONST_CHAR "<<yytext<<endl;
	error_count++;
}
''	{		if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	outLog<<"Error at line# "<<yylineno<<": EMPTY_CONST_CHAR "<<yytext<<endl;
	error_count++;
}

'\\'	{
			if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	outLog<<"Error at line# "<<yylineno<<": UNFINISHED_CONST_CHAR "<<yytext<<endl;
	error_count++;
}



{UNRECOGNIZED}	{
	if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	outLog<<"Error at line# "<<yylineno<<": UNRECOGNIZED_CHAR "<<yytext<<endl;
	error_count++;

}





<INITIAL><<EOF>>		{
	MainObj.printAllScope(outLog);
	outLog<<"Total lines: "<<yylineno<<endl;
	outLog<<"Total errors: "<<error_count<<endl;
	outLog<<"Total warnings: "<<warning_count<<endl;
	yyterminate();
}

\"	{
		if(newflag==true){
				if(indent!=tabCount){
					outLog<<"Line# "<<yylineno<<": warning, "<<indent<<" of tabs needed but got "<<tabCount<<" tabs."<<endl;
				warning_count++;
				}
				newflag=false;
			}
	BEGIN STRINGSTATE; 

}

<STRINGSTATE>\"		{
		if(multistring==0){
	
		outToken<<"<SINGLE LINE STRING, "<<logS<<">"<<endl;
		outLog<<"Line# "<<yylineno<<": Token <SINGLE LINE STRING> Lexeme "<<"\""<<inputS<<"\""<<" found"<<endl;
		}
		else{
		
		outToken<<"<MULTI LINE STRING, "<<logS<<">"<<endl;
		outLog<<"Line# "<<yylineno-linecount<<": Token <MULTI LINE STRING> Lexeme "<<"\""<<inputS<<"\""<<" found"<<endl;	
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
		multistring=1;
		
}
<STRINGSTATE>[\r]?[\n]	{
	outLog<<"Error at line# "<<yylineno-1<<": UNFINISHED_STRING "<<"\""<<inputS<<endl;
	error_count++;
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
	cout<<comment<<"p"<<endl;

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
	lineno++;
	linecount++;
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

int main(int argc,char *argv[]){
	
	if(argc!=2){
		printf("Please provide input file name and try again\n");
		return 0;
	}
	
	FILE *fin=fopen(argv[1],"r");
	if(fin==NULL){
		printf("Cannot open specified file\n");
		return 0;
	}
	
	
	
	MainObj.EnterScope();

	yyin= fin;
	yylex();
	fclose(yyin);
	return 0;
}