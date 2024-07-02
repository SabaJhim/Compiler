%{
#include<iostream>
#include<cstdlib>
#include<cstring>
#include<cmath>
#include<vector>
#include "2005030.h"


using namespace std;


extern FILE *yyin;
extern int error_count;
extern int lineno;
extern int yylineno;
extern int cSize;

ofstream outCode("code.asm");

ofstream outParse("parsetree.txt");
ofstream  outError("error.txt");
ofstream outLog("log.txt");

SymbolTable *table=new SymbolTable(11);
SymbolInfo* symbolInfo=new SymbolInfo();
vector<SymbolInfo*> declare;
vector<SymbolInfo*> params;
vector<SymbolInfo*> arg;
vector<SymbolInfo*> argumentList;
int isPmFunct=0;
int functionLine=0;
string returnType;

//Static Variables ICG
int stackOffset=0;
vector<SymbolInfo*> declareList;
int labelNo=1;
int paramOffset=4;

//Flags->ICG
int variableDeclare=0;
int codeSegment=0;
int localVarInitiate=0;
int ArrayFlag=0;
int specificLabel=1;
int paramCount=0;
int isMain=1;
int direction=0;
int line=0;



int yyparse(void);
int yylex(void);
void yyerror(char *s)
{
	//write your code
}

void setLeaf(SymbolInfo* symbol){
	symbol->isLeaf(true);
	symbol->setEndLine(symbol->startLine);
}
void setLine(SymbolInfo* symbol){
	symbol->startLine=symbol->sLine();
	symbol->endLine=symbol->eLine();

}
void printLineNo(){
	outCode<<"\t\t\t\t ;Line "<<line<<endl;
	line++;

}
void insertSymbol(SymbolInfo* type,SymbolInfo* c){
	string type1;
	for(int i=0;i<declare.size();i++){
		string name=declare[i]-> getName();
		string arrType=type->getType();
		bool status;
		declare[i]->specType=type->getType();
		if(declare[i]->isArray==1){
			type1="ARRAY";
		}
		 else{
			type1=type->getType();
		 }
		if(declare[i]->specType!="VOID"){
		if(table->current->tableId=="1"){
		 status=table->Insert(name,type1,params,0,type->getType());
		}
		else{
			if(type1!="ARRAY"){
			stackOffset=stackOffset+2;
			}
			else if(type1=="ARRAY"){
				stackOffset=stackOffset+2*declare[i]->ArraySize;
			}
			status=table->Insert(name,type1,params,0,type->getType(),stackOffset);	
			}
		}
		SymbolInfo* temp=table->LookUp(declare[i]-> getName());
		
		 if(type->getType()=="VOID" || type->specType=="VOID"){
			error_count++;
			outError<<"Line# "<<lineno<<": Variable or field \'"<<declare[i]->getName()<<"\' declared void"<<endl;
			
		 }
		 if(status==true){
			temp->isArray=declare[i]->isArray;

		 }
		if(status==false){
				if(temp->isFunct!=0){
					error_count++;
					outError<<"Line# "<<lineno<<": \'"<<declare[i]-> getName()<<"\' redeclared as different kind of symbol"<<endl;
					
				}
				else if(declare[i]->isArray==1 && temp->specType!=arrType){
					error_count++;
					outError<<"Line# "<<lineno<<": Conflicting types for\'"<<declare[i]-> getName()<<"\'"<<endl;
				}
				else if(temp->specType!=type->specType){
					error_count++;
					outError<<"Line# "<<lineno<<": Conflicting types for\'"<<declare[i]-> getName()<<"\'"<<endl;
				
				}
				
			}
		
		
	}

	declare.clear();
	
}

void insertFunc(SymbolInfo* type,SymbolInfo* name,int Fstatus){
	//0->not function 1->function 2->definition
	bool status=table->Insert(name-> getName(),type->getType(),params,Fstatus,type->getType());
	if(status==false){
		SymbolInfo* temp=table->LookUp(name-> getName());
		
		if(temp->isFunct==2){
			if(type->getType()!=temp->getType()){
				error_count++;
				outError<<"Line# "<<lineno-cSize<<": Conflicting types for \'"<<name-> getName()<<"\'"<<endl;
				return;
			}
			else if(type->parameterList.size()!=params.size()){
				error_count++;
				outError<<"Line# "<<lineno-cSize<<": Conflicting types for \'"<<name-> getName()<<"\'"<<endl;
				return;	
			}
			for(int i=0;i<params.size();i++){
				if(params[i]->getType()!=temp->parameterList[i]->getType()){
				error_count++;
				outError<<"Line# "<<lineno-cSize<<": Conflicting types for \'"<<name-> getName()<<"\'"<<endl;
				return;
				}
			}
		}
		else if(temp->isFunct==Fstatus){
			error_count++;
			outError<<"Line# "<<lineno-cSize<<": Redefinition of function \'"<<name->  getName()<<"\'"<<endl;

		}
		else if(temp->isFunct==0){
				error_count++;
				outError<<"Line# "<<lineno-cSize<<": \'"<<name->  getName()<<"\' redeclared as different kind of symbol"<<endl;
		}
	}
	
}

void GenerateOptCode(){
	ifstream in("code.asm");
	ofstream out("optCode.asm");
	int flag=0;
	 while(!in.eof()) 
 	 { 
    		string text; 
		string temp;
		
    		getline(in, text);
		if(text=="PUSH AX"){
			temp=temp+"PUSH AX";
			getline(in, text);
			flag=1;
			if(text=="POP AX"){
				flag=2;
			}
		} 
		if(text=="ADD AX, 0") {
			flag=2;
		}
		if(text=="MUL AX, 1") {
			flag=2;
		}
		if(flag==0){
    		out<< text << endl;
		}
		else if(flag==1) {
			out<< temp << endl;
			flag=0;
			temp="";

		}
		else if(flag==2) {
			flag=0;
			temp="";

		}
  } 

}

void insertParam(SymbolInfo* name){
	int a=(-1)*paramOffset;
	bool status=table->Insert(name->getName(),name->specType,params,0,"",a);
	paramOffset=paramOffset+2;

	
		if(status==false){
			error_count++;
			outError<<"Line# "<<lineno-cSize<<": Redefinition of parameter \'"<<name->  getName()<<"\'"<<endl;
			params.clear();
			return;
		}

}
void getLabel(SymbolInfo* head){
		if(head->getName()=="start" && head->getType()=="program"){
		getLabel(head->child[0]);
	}

	else if(head->getName()=="program" && head->getType()=="program unit"){
		getLabel(head->child[0]);
		getLabel(head->child[1]);
	}
	else if(head->getName()=="program" && head->getType()=="unit"){
		getLabel(head->child[0]);
	}

	else if(head->getName()=="unit" && head->getType()=="var_declaration"){
		getLabel(head->child[0]);
	}

	// variable declaration
	else if(head->getName()=="var_declaration" && head->getType()=="type_specifier declaration_list SEMICOLON"){
		
		
	}


	else if(head->getName()=="compound_statement" && head->getType()=="LCURL statements RCURL"){
		getLabel(head->child[1]);
	}
	else if(head->getName()=="statements" && head->getType()=="statement"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="statements" && head->getType()=="statements statement"){
		getLabel(head->child[0]);
		getLabel(head->child[1]);
	}
	else if(head->getName()=="statement" && head->getType()=="var_declaration"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="statement" && head->getType()=="expression_statement"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="expression_statement" && head->getType()=="expression SEMICOLON"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="expression" && head->getType()=="logic_expression"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="expression" && head->getType()=="variable ASSIGNOP logic_expression"){
		specificLabel++;
		getLabel(head->child[2]);
		getLabel(head->child[0]);
}

	else if(head->getName()=="statement"&& head->getType()=="PRINTLN LPAREN ID RPAREN SEMICOLON"){
		specificLabel++;
	}

	else if(head->getName()=="statement" && head->getType()=="RETURN expression SEMICOLON"){
		getLabel(head->child[1]);
	}
	else if(head->getName()=="statement" && head->getType()=="IF LPAREN expression RPAREN statement"){
		specificLabel=specificLabel+1;
		getLabel(head->child[2]);
		getLabel(head->child[4]);


	}
	else if(head->getName()=="statement" && head->getType()=="IF LPAREN expression RPAREN statement ELSE statement"){
		specificLabel=specificLabel+1;
		getLabel(head->child[2]);
		getLabel(head->child[4]);
		getLabel(head->child[6]);	
	}
	else if(head->getName()=="logic_expression" && head->getType()=="rel_expression"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="logic_expression" && head->getType()=="rel_expression LOGICOP rel_expression"){
		getLabel(head->child[0]);
		getLabel(head->child[2]);
	
		specificLabel=specificLabel+4;
	}
	else if(head->getName()=="rel_expression" && head->getType()=="simple_expression RELOP simple_expression"){
		getLabel(head->child[2]);
		getLabel(head->child[0]);
		specificLabel=specificLabel+3;


	}
	else if(head->getName()=="rel_expression" && head->getType()=="simple_expression"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="simple_expression" && head->getType()=="simple_expression ADDOP term"){
		//cout<<"Khona"<<endl;
		getLabel(head->child[0]);
		getLabel(head->child[2]);
		
	}
	else if(head->getName()=="statement" && head->getType()=="compound_statement"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="simple_expression" && head->getType()=="term"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="term" && head->getType()=="unary_expression"){
		getLabel(head->child[0]);
		
	}
	else if(head->getName()=="term" && head->getType()=="term MULOP unary_expression"){
		getLabel(head->child[2]);
		getLabel(head->child[0]);
	}

	else if(head->getName()=="unary_expression" && head->getType()=="factor"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="unary_expression" && head->getType()=="ADDOP unary_expression"){
		getLabel(head->child[1]);
		
	}
	else if(head->getName()=="unary_expression" && head->getType()=="NOT unary_expression"){
		getLabel(head->child[1]);
		
	}
	else if(head->getName()=="factor" && head->getType()=="CONST_INT"){
		return;
		
	}
	else if(head->getName()=="factor" && head->getType()=="variable"){
		getLabel(head->child[0]);
	}
	else if(head->getName()=="variable" && head->getType()=="ID"){
		return;
	}

	else if(head->getName()=="factor" && head->getType()=="variable INCOP"){
		getLabel(head->child[0]);
		specificLabel++;
	}
	else if(head->getName()=="factor" && head->getType()=="variable DECOP"){
		
		getLabel(head->child[0]);
		specificLabel++;

	}
}
void getDeclare(SymbolInfo* head){

	if(head->getType()=="ID" && head->Leaf==true && head->isFunct==0){
		declareList.push_back(head);
	}
	for(int i=0;i<head->getChild().size();i++){
		getDeclare(head->child[i]);
	}

}
void Variable(SymbolInfo* head){

	getDeclare(head);
		for(auto symbol:declareList){
			if(table->getScopeNumber(symbol)=="1"){
				if(symbol->isArray==0){
				outCode<<"\t"<<symbol->getName()<<" "<<"DW 1 DUP (0000H)"<<endl;
				}
				if(symbol->isArray==1){
					outCode<<"\t"<<symbol->getName()<<" "<<"DW "<<symbol->ArraySize<<" DUP (0000H)"<<endl;
				}	
			}
			else{
				if(localVarInitiate==0){
				outCode<<"\tPUSH BP"<<endl;
	 			outCode<<"\tMOV BP, SP"<<endl;
				}
				localVarInitiate=1;
				if(symbol->isArray==0){
				outCode<<"\tSUB SP, 2"<<endl;
				stackOffset=stackOffset+2;
				}
				if(symbol->isArray==1){
				outCode<<"\tSUB SP, "<<(symbol->ArraySize)*2<<endl;
				stackOffset=stackOffset+(symbol->ArraySize)*2;	
				}

			}
		}
		declareList.clear();

}


void ParseTree(SymbolInfo* head){

	if(head->getName()=="start" && head->getType()=="program"){
		//cout<<"Hi"<<endl;
		printLineNo();
		ParseTree(head->child[0]);
		
	}

	else if(head->getName()=="program" && head->getType()=="program unit"){
		printLineNo();
		ParseTree(head->child[0]);
		ParseTree(head->child[1]);
	}
	else if(head->getName()=="program" && head->getType()=="unit"){
		printLineNo();
		ParseTree(head->child[0]);
	}

	else if(head->getName()=="unit" && head->getType()=="var_declaration"){
		printLineNo();
		ParseTree(head->child[0]);
	}

	// variable declaration
	else if(head->getName()=="var_declaration" && head->getType()=="type_specifier declaration_list SEMICOLON"){
		printLineNo();
		Variable(head->child[1]);
		
		
	}


	//function Definition
	else if(head->getName()=="unit" && head->getType()=="func_definition"){
		printLineNo();
		if(codeSegment==0){
			outCode<<".Code"<<endl;
		}
		codeSegment=1;
		variableDeclare=1;
		ParseTree(head->child[0]);	
	}

	else if(head->getName()=="func_definition" && head->getType()=="type_specifier ID LPAREN RPAREN compound_statement"){
		printLineNo();
		outCode<<head->child[1]->getName()<<" PROC"<<endl;
		
		if(head->child[1]->getName()=="main"){
			outCode<<"\tMOV AX, @DATA"<<endl;
			outCode<<"\tMOV DS, AX"<<endl;
			isMain=1;
		}
		else{
			outCode<<"\tPUSH BP"<<endl;
			outCode<<"\tMOV BP, SP"<<endl;
			isMain=0;
			localVarInitiate=1;
			
		}
		
		ParseTree(head->child[4]);
		if(head->child[1]->getName()=="main"){
		outCode<<"L"<<labelNo<<":"<<endl;
		outCode<<"\tADD SP,"<<stackOffset<<endl;
		outCode<<"\tPOP BP"<<endl;
		outCode<<"\tMOV AX,4CH"<<endl;
		outCode<<"\tINT 21H"<<endl;
		outCode<<"main ENDP"<<endl;
		outCode<<";-------------------------------"<<endl;
         	outCode<<";print library "<<endl;       
		outCode<<";-------------------------------"<<endl;
		outCode<<";-------------------------------"<<endl;
		outCode<<"END main"<<endl;
		GenerateOptCode();
		}
		else{

		if(paramCount==0){
		outCode<<"L"<<labelNo<<":"<<endl;
		labelNo++;
		outCode<<"\tPOP BP"<<endl;
			outCode<<"\tRET"<<endl;
		}
			outCode<<head->child[1]->getName()<<" ENDP"<<endl;
			
		}
		
	}
	else if(head->getName()=="func_definition" && head->getType()=="type_specifier ID LPAREN parameter_list RPAREN compound_statement"){
		printLineNo();
		outCode<<head->child[1]->getName()<<" PROC"<<endl;
		outCode<<"\tPUSH BP"<<endl;
		outCode<<"\tMOV BP, SP"<<endl;
		isMain=0;
		localVarInitiate=1;
		paramCount=head->child[1]->parameterList.size();
		ParseTree(head->child[3]);
		ParseTree(head->child[5]);
		outCode<<head->child[1]->getName()<<" ENDP"<<endl;
	}
	else if(head->getName()=="parameter_list" && head->getType()=="parameter_list COMMA type_specifier ID"){
		printLineNo();
		cout<<head->child[3]->stackOffset<<endl;
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="parameter_list" && head->getType()=="parameter_list COMMA type_specifier"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="parameter_list" && head->getType()=="type_specifier ID"){
		printLineNo();
		cout<<head->child[1]->stackOffset<<endl;
	}
	else if(head->getName()=="parameter_list" && head->getType()=="type_specifier"){
		printLineNo();
	}
	else if(head->getName()=="compound_statement" && head->getType()=="LCURL statements RCURL"){
		//cout<<head->child[1]->getName()<<head->child[1]->getType()<<endl;
		printLineNo();
		ParseTree(head->child[1]);
	}
	else if(head->getName()=="statements" && head->getType()=="statement"){
		//cout<<head->child[0]->getName()<<head->child[0]->getType()<<endl;
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="statements" && head->getType()=="statements statement"){
		printLineNo();
		ParseTree(head->child[0]);
		ParseTree(head->child[1]);
		
	}
	else if(head->getName()=="statement" && head->getType()=="var_declaration"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="statement" && head->getType()=="expression_statement"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="expression_statement" && head->getType()=="expression SEMICOLON"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="expression" && head->getType()=="logic_expression"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="expression" && head->getType()=="variable ASSIGNOP logic_expression"){
		printLineNo();
		outCode<<"\nL"<<labelNo<<":"<<endl;
		labelNo++;
		ParseTree(head->child[2]);
		outCode<<"\tPOP AX"<<endl;
		if(head->child[0]->child[0]->isArray==0){

		if(table->getScopeNumber(head->child[0]->child[0])=="1" && head->child[0]->child[0]->stackOffset==0){
			printLineNo();
			cout<<head->child[0]->child[0]->getName()<<head->child[0]->child[0]->stackOffset<<endl;
		outCode<<"\tMOV "<<head->child[0]->child[0]->getName()<<", AX"<<endl;
		}
		else if(head->child[0]->child[0]->stackOffset<0){
		
		outCode<<"\tMOV "<<"[BP+"+to_string((-1)*head->child[0]->child[0]->stackOffset)+"]"<<",AX"<<endl;	
		}
		else{
			printLineNo();
		outCode<<"\tMOV "<<"[BP-"+to_string(head->child[0]->child[0]->stackOffset)+"]"<<",AX"<<endl;	
		}
	}
	
	if(head->child[0]->child[0]->isArray==1){
		if(table->getScopeNumber(head->child[0]->child[0])=="1"){
		 //try later
		outCode<<"\tPUSH AX"<<endl;
		ParseTree(head->child[0]->child[2]);
		outCode<<"\tMOV BX, 2"<<endl;
		outCode<<"\tMUL BX"<<endl;
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tMOV "<<head->child[0]->child[0]->getName()<<"[BX]"<<", AX"<<endl;	
		}
		else{
		outCode<<"\tPUSH AX"<<endl;
		ParseTree(head->child[0]->child[2]);
		outCode<<"\tMOV BX, 2"<<endl;
		outCode<<"\tMUL BX"<<endl;
		outCode<<"\tMOV BX, "<<head->child[0]->child[0]->stackOffset<<endl;
		//cout<<head->child[0]->child[0]->stackOffset<<head->child[0]->child[0]->getName()<<endl;
		outCode<<"\tSUB BX, AX"<<endl;
		outCode<<"\tMOV SI, BX"<<endl;
		outCode<<"\tNEG SI"<<endl;
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tMOV [BP+SI],AX"<<endl;
		}
	}




}

	else if(head->getName()=="statement"&& head->getType()=="PRINTLN LPAREN ID RPAREN SEMICOLON"){
		printLineNo();
		outCode<<"\nL"<<labelNo<<":"<<endl;
		labelNo++;
		//cout<<"Hello"<<endl;
		if(table->getScopeNumber(head->child[2])=="1" && head->child[2]->stackOffset==0){
			
		outCode<<"\tMOV AX , "<<head->child[2]->getName()<<endl;
		}
		else if(head->child[2]->stackOffset<0){
		outCode<<"\tMOV AX , "<<"[BP+"+to_string((-1)*head->child[2]->stackOffset)+"]"<<endl;	
		}
		else{
		outCode<<"\tMOV AX , "<<"[BP-"+to_string(head->child[2]->stackOffset)+"]"<<endl;
			}
		outCode<<"\tCALL print_output"<<endl;
		outCode<<"\tCALL new_line"<<endl;
	}
	else if(head->getName()=="statement" && head->getType()=="RETURN expression SEMICOLON"){
		printLineNo();
		if(isMain==0){
		outCode<<"L"<<labelNo<<":"<<endl;
		labelNo++;
		ParseTree(head->child[1]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"L"<<labelNo<<":"<<endl;
		labelNo++;
		outCode<<"\tADD SP, "<<stackOffset<<endl;
		stackOffset=0;
		outCode<<"\tPOP BP"<<endl;
		if(paramCount==0){
			outCode<<"\tRET"<<endl;
		}
		else{
			outCode<<"\tRET "<<2*paramCount<<endl;

		}
		}
	}
	else if(head->getName()=="statement" && head->getType()=="compound_statement"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="statement" && head->getType()=="IF LPAREN expression RPAREN statement"){
		printLineNo();
		outCode<<"\nL"<<labelNo<<":"<<endl;
		labelNo++;
		ParseTree(head->child[2]);
		outCode<<"\tCMP AX ,1"<<endl;
		outCode<<"\tJE L"<<labelNo<<endl;
		getLabel(head->child[4]);
		cout<<specificLabel<<endl;
		int label_end=labelNo+specificLabel-1;
		specificLabel=1;
		outCode<<"\tJMP L"<<label_end<<endl;
		ParseTree(head->child[4]);


	}
	else if(head->getName()=="statement" && head->getType()=="IF LPAREN expression RPAREN statement ELSE statement"){
		printLineNo();
		outCode<<"\nL"<<labelNo<<":"<<endl;
		labelNo++;
		ParseTree(head->child[2]);
		outCode<<"\tCMP AX ,1"<<endl;
		outCode<<"\tJE L"<<labelNo<<endl;
		getLabel(head->child[4]);
		//cout<<specificLabel<<endl;
		int label_end=labelNo+specificLabel-1;
		specificLabel=1;
		outCode<<"\tJMP L"<<label_end<<endl;
		ParseTree(head->child[4]);
		getLabel(head->child[6]);
		//cout<<specificLabel<<endl;
		label_end=labelNo+specificLabel-1;
		specificLabel=1;
		outCode<<"\tJMP L"<<label_end<<endl;
		ParseTree(head->child[6]);
	}
else if(head->getName()=="statement" && head->getType()=="FOR LPAREN expression_statement expression_statement expression RPAREN statement"){
		printLineNo();
		ParseTree(head->child[2]);
		int initLevel=labelNo;
		outCode<<"L"<<labelNo<<":"<<endl;
		labelNo++;
		ParseTree(head->child[3]);
		outCode<<"\tCMP AX ,1"<<endl;
		outCode<<"\tJGE L"<<labelNo+1<<endl;
		getLabel(head->child[6]);
		//cout<<specificLabel<<endl;
		int label_end=labelNo+specificLabel;
		specificLabel=1;
		outCode<<"\tJMP L"<<label_end<<endl;
		int incLevel=labelNo;
		ParseTree(head->child[4]);
		outCode<<"\tJMP L"<<initLevel<<endl;
		ParseTree(head->child[6]);
		outCode<<"\tJMP L"<<incLevel<<endl;


}
else if(head->getName()=="statement" && head->getType()=="WHILE LPAREN expression RPAREN statement"){
		printLineNo();
		int initLevel=labelNo;
		outCode<<"L"<<labelNo<<":"<<endl;
		labelNo++;
		ParseTree(head->child[2]);
		outCode<<"\tCMP AX ,1"<<endl;
		outCode<<"\tJGE L"<<labelNo<<endl;
		getLabel(head->child[4]);
		//cout<<specificLabel<<endl;
		int label_end=labelNo+specificLabel-1;
		specificLabel=1;
		outCode<<"\tJMP L"<<label_end<<endl;
		ParseTree(head->child[4]);
		outCode<<"\tJMP L"<<initLevel<<endl;


}
	else if(head->getName()=="logic_expression" && head->getType()=="rel_expression"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="logic_expression" && head->getType()=="rel_expression LOGICOP rel_expression"){
		printLineNo();
		if(head->child[1]->getName()=="||"){
		ParseTree(head->child[0]);
		outCode<<"\tCMP AX, 0"<<endl;
		outCode<<"\tJNE L"<<labelNo+1<<endl;
		outCode<<"\tJMP L"<<labelNo<<endl;
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[2]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tCMP AX, 0"<<endl;
		outCode<<"\tJNE L"<<labelNo+1<<endl;
		outCode<<"\tJMP L"<<labelNo+3<<endl;
		outCode<<"L"<<labelNo+1<<":"<<endl;
		outCode<<"\tMOV AX, 1"<<endl;
		outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		outCode<<"L"<<labelNo+3<<":"<<endl;
		outCode<<"\tMOV AX, 0"<<endl;
		outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		outCode<<"L"<<labelNo+2<<":"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		labelNo=labelNo+4;
		}
		if(head->child[1]->getName()=="&&"){
		ParseTree(head->child[0]);
		outCode<<"\tCMP AX, 0"<<endl;
		outCode<<"\tJE L"<<labelNo+1<<endl;
		outCode<<"\tJMP L"<<labelNo<<endl;
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[2]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tCMP AX, 0"<<endl;
		outCode<<"\tJE L"<<labelNo+1<<endl;
		outCode<<"\tJMP L"<<labelNo+3<<endl;
		outCode<<"L"<<labelNo+1<<":"<<endl;
		outCode<<"\tMOV AX, 0"<<endl;
		outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		outCode<<"L"<<labelNo+3<<":"<<endl;
		outCode<<"\tMOV AX, 1"<<endl;
		outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		outCode<<"L"<<labelNo+2<<":"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		labelNo=labelNo+4;
		}
	}
	else if(head->getName()=="rel_expression" && head->getType()=="simple_expression RELOP simple_expression"){
		printLineNo();
		ParseTree(head->child[2]);
		outCode<<"\tMOV BX,AX"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tCMP AX,BX"<<endl;
		if(head->child[1]->getName()=="<="){
			outCode<<"\tJLE "<<"L"<<labelNo<<endl;
			outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		}
		else if(head->child[1]->getName()=="<"){
			outCode<<"\tJL "<<"L"<<labelNo<<endl;
			outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		}
		else if(head->child[1]->getName()==">"){
			outCode<<"\tJG "<<"L"<<labelNo<<endl;
			outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		}

		else if(head->child[1]->getName()==">="){
			outCode<<"\tJGE "<<"L"<<labelNo<<endl;
			outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		}
		else if(head->child[1]->getName()=="=="){
			outCode<<"\tJE "<<"L"<<labelNo<<endl;
			outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		}
		else if(head->child[1]->getName()=="!="){
			outCode<<"\tJNE "<<"L"<<labelNo<<endl;
			outCode<<"\tJMP "<<"L"<<labelNo+2<<endl;
		}

		outCode<<"L"<<labelNo<<":"<<endl;
		outCode<<"\tMOV AX, 1"<<endl;
		outCode<<"\tJMP L"<<labelNo+1<<endl;

		outCode<<"L"<<labelNo+2<<":"<<endl;
		outCode<<"\tMOV AX, 0"<<endl;
		outCode<<"\tJMP L"<<labelNo+1<<endl;
		outCode<<"L"<<labelNo+1<<":"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		labelNo=labelNo+3;


	}
	else if(head->getName()=="rel_expression" && head->getType()=="simple_expression"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="simple_expression" && head->getType()=="simple_expression ADDOP term"){
		printLineNo();
		if(head->child[1]->getName()=="+"){
		ParseTree(head->child[0]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tMOV BX,AX"<<endl;
		ParseTree(head->child[2]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tADD AX,BX"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		}
		else if(head->child[1]->getName()=="-"){
		if(head->child[1]->getName()=="-"){
		ParseTree(head->child[0]);
		outCode<<"\tMOV BX,AX"<<endl;
		ParseTree(head->child[2]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tSUB AX,BX"<<endl;
		outCode<<"\tPUSH AX"<<endl;	
		}
	}
}
	else if(head->getName()=="simple_expression" && head->getType()=="term"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="term" && head->getType()=="unary_expression"){
		printLineNo();
		ParseTree(head->child[0]);
		
	}
	else if(head->getName()=="term" && head->getType()=="term MULOP unary_expression"){
		printLineNo();
		ParseTree(head->child[2]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tMOV CX,AX"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tPOP AX"<<endl;
		outCode<<"\tCWD"<<endl;
		
		if(head->child[1]->getName()=="*"){
		outCode<<"\tMUL CX"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		}
		else if(head->child[1]->getName()=="%"){
			outCode<<"\tDIV CX"<<endl;
			outCode<<"\tPUSH DX"<<endl;
			outCode<<"\tPOP AX"<<endl;
			outCode<<"\tPUSH AX"<<endl;

		}
		else if(head->child[1]->getName()=="/"){
			outCode<<"\tDIV CX"<<endl;
			outCode<<"\tPUSH AX"<<endl;
		}
	}

	else if(head->getName()=="unary_expression" && head->getType()=="factor"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="unary_expression" && head->getType()=="ADDOP unary_expression"){
		printLineNo();
		ParseTree(head->child[1]);
		if(head->child[0]->getName()=="-"){
		outCode<<"\tNEG AX"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		
		}
	}
	else if(head->getName()=="unary_expression" && head->getType()=="NOT unary_expression"){
		printLineNo();
		ParseTree(head->child[1]);
		if(head->child[0]->getName()=="-"){
		outCode<<"\tNOT AX"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		
		}
	}
	else if(head->getName()=="factor" && head->getType()=="CONST_INT"){
		printLineNo();
		outCode<<"\tMOV AX, "<<head->child[0]->getName()<<endl;
		outCode<<"\tPUSH AX"<<endl;
		
		
	}
	else if(head->getName()=="factor" && head->getType()=="variable"){
		printLineNo();
		ParseTree(head->child[0]);
	}
	else if(head->getName()=="variable" && head->getType()=="ID"){
		if(table->getScopeNumber(head->child[0])=="1" && head->child[0]->stackOffset==0 ){
			cout<<head->child[0]->getName()<<head->child[0]->stackOffset<<endl;
			outCode<<"\tMOV AX , "<<head->child[0]->getName()<<endl;
		}
		else if(head->child[0]->stackOffset<0){
		outCode<<"\tMOV AX , "<<"[BP+"+to_string((-1)*head->child[0]->stackOffset)+"]"<<endl;	
		}
		else{
		outCode<<"\tMOV AX, "<<"[BP-"+to_string(head->child[0]->stackOffset)+"]"<<endl;	
		}
		outCode<<"\tPUSH AX"<<endl;
		

	}
	else if(head->getName()=="variable" && head->getType()=="ID LSQUARE expression RSQUARE"){
		ParseTree(head->child[2]);
		
		if(table->getScopeNumber(head->child[0])=="1"){
		outCode<<"\tMOV BX, 2"<<endl;
		outCode<<"\tMUL BX"<<endl;
		outCode<<"\tMOV AX, "<<head->child[0]->getName()<<"[BX]"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		
		}
		else{
		outCode<<"\tMOV BX, 2"<<endl;
		outCode<<"\tMUL BX"<<endl;
		outCode<<"\tMOV BX, "<<head->child[0]->stackOffset<<endl;
		outCode<<"\tSUB BX, AX"<<endl;
		outCode<<"\tMOV SI, BX"<<endl;
		outCode<<"\tNEG SI"<<endl;
		outCode<<"\tMOV AX, [BP+SI]"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		
		
		
			
		}
	}

	else if(head->getName()=="factor" && head->getType()=="variable INCOP"){
	printLineNo();
	if(table->getScopeNumber(head->child[0]->child[0])=="1"){
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tINC AX"<<endl;
		outCode<<"\tMOV "<<head->child[0]->child[0]->getName()<<", AX"<<endl;
		//outCode<<"\tPUSH AX"<<endl;
		}
		else if(head->child[0]->child[0]->stackOffset<0){
		printLineNo();
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tINC AX"<<endl;
		outCode<<"\tMOV "<<"[BP+"+to_string((-1)*head->child[0]->child[0]->stackOffset)+"]"<<", AX"<<endl;
		//outCode<<"\tPUSH AX"<<endl;
		}
		else{
		printLineNo();
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tINC AX"<<endl;
		outCode<<"\tMOV "<<"[BP-"+to_string(head->child[0]->child[0]->stackOffset)+"]"<<", AX"<<endl;
		outCode<<"\tPUSH AX"<<endl;	
		}
		labelNo++;
	}
	else if(head->getName()=="factor" && head->getType()=="variable DECOP"){
		printLineNo();
		if(table->getScopeNumber(head->child[0]->child[0])=="1"){
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tDEC AX"<<endl;
		outCode<<"\tMOV "<<head->child[0]->child[0]->getName()<<", AX"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		}
		else if(head->child[0]->child[0]->stackOffset<0){
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tDEC AX"<<endl;
		outCode<<"\tMOV "<<"[BP+"+to_string((-1)*head->child[0]->child[0]->stackOffset)+"]"<<", AX"<<endl;
		outCode<<"\tPUSH AX"<<endl;
		}
		else{
		outCode<<"L"<<labelNo<<":"<<endl;
		ParseTree(head->child[0]);
		outCode<<"\tDEC AX"<<endl;
		outCode<<"\tMOV "<<"[BP-"+to_string(head->child[0]->child[0]->stackOffset)+"]"<<", AX"<<endl;
		outCode<<"\tPUSH AX"<<endl;
			
		}
		labelNo++;

	}
	

	//function call
	else if(head->getName()=="factor" && head->getType()=="ID LPAREN argument_list RPAREN"){
		printLineNo();
		ParseTree(head->child[2]);
		outCode<<"\tCALL "<<head->child[0]->getName()<<endl;
		outCode<<"\tPUSH AX"<<endl;


	}
	else if(head->getName()=="argument_list" && head->getType()=="arguments"){
		printLineNo();
		ParseTree(head->child[0]);

	}
	else if(head->getName()=="argument_list" && head->getType()==""){
		return;
	}
	else if(head->getName()=="arguments" && head->getType()=="arguments COMMA logic_expression"){
		printLineNo();
		ParseTree(head->child[2]);
		ParseTree(head->child[0]);
		
	}
	else if(head->getName()=="arguments" && head->getType()=="logic_expression"){
		printLineNo();
		ParseTree(head->child[0]);
	}




}
void initial_Print(SymbolInfo* head){
	//initiation
	outCode<<".MODEL SMALL\n.STACK 1000H\n.DATA\nnumber DB \t\"00000$\""<<endl;
	ParseTree(head);
}

void PrintTree(SymbolInfo* head,int depth){
	for(int i=0;i<depth;i++){
		outParse<<" ";
	}
	if(head->Leaf==false){
	outParse<<head->getName()<<" : "<<head->getType()<<" \t<Line: "<<head->startLine<<"-"<<head->endLine<<">"<<endl;
	}
	else if(head->Leaf==true){
	outParse<<head->getType()<<" : "<<head->getName()<<"\t<Line: "<<head->startLine<<">"<<endl;
	
	}
	for(int i=0;i<head->getChild().size();i++){
		PrintTree(head->child[i],depth+1);
	}
	

}

bool typeCheck(SymbolInfo* arg,SymbolInfo* temp){
	
	if(arg->specType==temp->specType){
		return true;
	}

	else if(arg->getType()=="CONST_INT"){
		if(temp->specType=="INT"){
			return true;
		}
		else{
			return false;
		}
	}
	else if(arg->getType()=="CONST_FLOAT"){
		if(temp->specType=="FLOAT"){
			return true;
		}
		else{
			return false;
		}
	}
	else if(arg->getType()=="CONST_CHAR"){
		if(temp->specType=="CHAR"){
			return true;
		}
		else{
			return false;
		}
	}
	return false;

}
void getArgs(SymbolInfo* head){
	
	if(head->getName()=="logic_expression"){
		argumentList.push_back(head);
		return;
	
	}
	for(int i=0;i<head->getChild().size();i++){
		getArgs(head->child[i]);
	}
	

}


void checkArgs(SymbolInfo* head){
	SymbolInfo* temp=table->LookUp(head->  getName());
	
	if(temp==nullptr){
		error_count++;
		outError<<"Line# "<<lineno<<": Undeclared function \'"<<head->  getName()<<"\'"<<endl;
	}
	else{
		if(argumentList.size()>temp->parameterList.size()){
			error_count++;
			outError<<"Line# "<<lineno<<": Too many arguments to function \'"<<temp->  getName()<<"\'"<<endl;
			argumentList.clear();
			arg.clear();
			
			return;

		}
		else if(argumentList.size()<temp->parameterList.size()){
			error_count++;
			outError<<"Line# "<<lineno<<": Too few arguments to function \'"<<temp->  getName()<<"\'"<<endl;
			argumentList.clear();
			arg.clear();
		
			return;

		}
		for(int i=0;i<argumentList.size();i++){
			bool status=typeCheck(argumentList[i],temp->parameterList[i]);
			if(status==false){
				error_count++;
				outError<<"Line# "<<lineno<<": Type mismatch for argument "<<i+1<<" of \'"<<temp-> getName()<<"\'"<<endl;
			}
		}
	}
	argumentList.clear();
	arg.clear();

}

void deleteTree(SymbolInfo* head){

	if(head->Leaf==true){
		delete head;
		return;
	}

	for(int i=0;i<head->getChild().size();i++){
		deleteTree(head->child[i]);
		
	}

}
void checkSides(SymbolInfo* s1,SymbolInfo* s2){
	if(s1->specType!=s2->specType){
		if(s1->specType=="VOID"||s2->specType=="VOID"){
			error_count++;
			outError<<"Line# "<<lineno<<": Void cannot be used in expression "<<endl;
			s1->specType="Error";
			s2->specType="Error";
		}
		else{
			s1->specType="FLOAT";
			s2->specType="FLOAT";
		}
	}
}
void checkAssign(SymbolInfo* s1,SymbolInfo* s2){
	if(s1->specType=="INT"&& s2->specType=="FLOAT"){
		error_count++;
		outError<<"Line# "<<lineno<<": Warning: possible loss of data in assignment of FLOAT to INT"<<endl;

	}
	else if(s1->specType=="VOID"||s2->specType=="VOID"){
		error_count++;
			outError<<"Line# "<<lineno<<": Void cannot be used in expression "<<endl;
		
		}
}

void checkIndex(SymbolInfo* a){
	if(a->specType!="INT"&&a->specType!="CONST_INT"){
		error_count++;
		outError<<"Line# " <<lineno<<": Array subscript is not an integer"<<endl;

	}
}

void checkModulus(SymbolInfo* a,SymbolInfo* b){
	if(a->specType!="INT" && a->specType!="CONST_INT"){
		error_count++;
		outError<<"Line# "<<lineno<<": Operands of modulus must be integers "<<endl;
		return; 
	}
	if(b->specType!="INT" && b->specType!="CONST_INT"){
		error_count++;
		outError<<"Line# "<<lineno<<": Operands of modulus must be integers "<<endl; 
	}
}

void checkZero(SymbolInfo* a){
	if(a->isZero==1){
		error_count++;
		outError<<"Line# "<<lineno<<": Warning: division by zero i=0f=1Const=0"<<endl;

	}
}


%}

%union{
    SymbolInfo* symbol; 
	
}

%token<symbol> IF ELSE FOR WHILE ID DO BREAK INT CHAR FLOAT DOUBLE VOID RETURN SWITCH CASE DEFAULT CONTINUE
%token<symbol> CONST_INT CONST_FLOAT CONST_CHAR ADDOP MULOP INCOP RELOP ASSIGNOP LOGICOP BITOP NOT LPAREN RPAREN LCURL RCURL LSQUARE RSQUARE COMMA SEMICOLON
%token<symbol> PRINTLN DECOP LOWER_THAN_ELSE
%type<symbol>start program unit var_declaration func_declaration func_definition type_specifier parameter_list compound_statement statements declaration_list statement expression_statement expression variable logic_expression rel_expression simple_expression term unary_expression factor argument_list arguments 


%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE


%%

start : program
	{

		outLog<<"start : program "<<endl;
		$$=new SymbolInfo("start","program");
		$$->addChild($1);
		setLine($$);
		PrintTree($$,0);
		initial_Print($$);
		outLog<<"Total Lines: "<<lineno<<endl;
		outLog<<"Total Errors: "<<error_count<<endl;
		
		
	}
	;

program : program unit{
		outLog<<"program : program unit "<<endl;
		$$=new SymbolInfo("program","program unit");
		$$->addChild($1);
		$$->addChild($2);
		setLine($$);
		

		} 
	| unit{
		outLog<<"program : unit "<<endl;
		$$=new SymbolInfo("program","unit");
		$$->addChild($1);
		setLine($$);
		
	}
	;
	
unit : var_declaration{
			outLog<<"unit : var_declaration"<<endl;
			$$=new SymbolInfo("unit","var_declaration");
			$$->addChild($1);
			setLine($$);
			
		}
     | func_declaration{
			outLog<<"unit : func_declaration"<<endl;
			$$=new SymbolInfo("unit","func_declaration");
			$$->addChild($1);
			setLine($$);
			
     }
     | func_definition{
			outLog<<"unit : func_definition  "<<endl;
			$$=new SymbolInfo("unit","func_definition");
			$$->addChild($1);
			setLine($$);
			stackOffset=0;
			paramOffset=4;
			

     }
     ;
     
func_declaration : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON{
			outLog<<"func_declaration : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON"<<endl;
			$$=new SymbolInfo("func_declaration","type_specifier ID LPAREN parameter_list RPAREN SEMICOLON");
			
			
			setLeaf($2);
			setLeaf($3);
			setLeaf($5);
			setLeaf($6);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			$$->addChild($4);
			$$->addChild($5);
			$$->addChild($6);
			setLine($$);
			$2->specType=$1->getType();
			insertFunc($1,$2,2);
			SymbolInfo* f=table->LookUp($2->getName());
			$2->parameterList=f->parameterList;
			params.clear();
			
			

		}
		| type_specifier ID LPAREN RPAREN SEMICOLON{
			outLog<<"func_declaration : type_specifier ID LPAREN RPAREN SEMICOLON"<<endl;
			$$=new SymbolInfo("func_declaration","type_specifier ID LPAREN RPAREN SEMICOLON");
			setLeaf($2);
			setLeaf($3);
			setLeaf($4);
			setLeaf($5);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			$$->addChild($4);
			$$->addChild($5);
			setLine($$);
			$2->specType=$1->getType();
			insertFunc($1,$2,2);
			
		}
		;
		 
func_definition : type_specifier ID LPAREN parameter_list RPAREN compound_statement{
		outLog<<"func_definition : type_specifier ID LPAREN parameter_list RPAREN compound_statement"<<endl;
		$$=new SymbolInfo("func_definition","type_specifier ID LPAREN parameter_list RPAREN compound_statement");
		setLeaf($2);
		setLeaf($3);
		setLeaf($5);
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		$$->addChild($5);
		$$->addChild($6);
		setLine($$);
		$2->specType=$1->getType();
		insertFunc($1,$2,1);
		SymbolInfo* f=table->LookUp($2->getName());
		$2->parameterList=f->parameterList;
		params.clear();
		
		

		}
		| type_specifier ID LPAREN RPAREN compound_statement{
			outLog<<"func_definition : type_specifier ID LPAREN RPAREN compound_statement"<<endl;
			$$=new SymbolInfo("func_definition","type_specifier ID LPAREN RPAREN compound_statement");
			setLeaf($2);
			setLeaf($3);
			setLeaf($4);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			$$->addChild($4);
			$$->addChild($5);
			setLine($$);
			$2->specType=$1->getType();
			
			insertFunc($1,$2,1);
			
		}
 		;				


parameter_list  : parameter_list COMMA type_specifier ID{
			outLog<<"parameter_list  : parameter_list COMMA type_specifier ID"<<endl;
			$$=new SymbolInfo("parameter_list","parameter_list COMMA type_specifier ID");
			setLeaf($2);
			setLeaf($4);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			$$->addChild($4);
			setLine($$);
			$4->specType=$3->getType();
			$4->stackOffset=(-1)*paramOffset;
			paramOffset=paramOffset+2;
			params.push_back($4);
			
			

			}
		| parameter_list COMMA type_specifier{
			outLog<<"parameter_list  : parameter_list COMMA type_specifier"<<endl;
			$$=new SymbolInfo("parameter_list","parameter_list COMMA type_specifier");
			setLeaf($2);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			
			setLine($$);
			
		}
 		| type_specifier ID{
			outLog<<"parameter_list  : type_specifier ID"<<endl;
			$$=new SymbolInfo("parameter_list","type_specifier ID");
			setLeaf($2);
			$$->addChild($1);
			$$->addChild($2);
			setLine($$);
			$2->specType=$1->getType();
			$2->stackOffset=(-1)*paramOffset;
			paramOffset=paramOffset+2;
			params.push_back($2);
			

		}
		| type_specifier{
			outLog<<"parameter_list  : type_specifier"<<endl;
			$$=new SymbolInfo("parameter_list","type_specifier");
			$$->addChild($1);
			
			setLine($$);
		}
 		;



 		
compound_statement : LCURL statements RCURL{
			outLog<<"compound_statement : LCURL statements RCURL  "<<endl;
			if(params.size()>0){
				paramOffset=4;
				for(int i=0;i<params.size();i++){

					insertParam(params[i]);
				}
				
			}
			for(int i=0;i<params.size();i++){
					SymbolInfo* temp=table->LookUp(params[i]->getName());
					params[i]->stackOffset=temp->stackOffset;
					//cout<<params[i]->stackOffset<<endl;
				}

			$$=new SymbolInfo("compound_statement","LCURL statements RCURL");
			setLeaf($1);
			setLeaf($3);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			setLine($$);
			table->printAllScope(outLog);
			table->ExitScope();
			

			}
 		    | LCURL RCURL{
			outLog<<"compound_statement : LCURL RCURL"<<endl;
			if(params.size()>0){
				for(int i=0;i<params.size();i++){
					paramOffset=4;
					insertParam(params[i]);
				}
				
			}
			for(int i=0;i<params.size();i++){
					SymbolInfo* temp=table->LookUp(params[i]->getName());
					params[i]->stackOffset=temp->stackOffset;
				}
			$$=new SymbolInfo("compound_statement","LCURL RCURL");
			setLeaf($1);
			setLeaf($2);
			$$->addChild($1);
			$$->addChild($2);
			setLine($$);
			table->printAllScope(outLog);
			table->ExitScope();
			
		    }
 		    ;
 		    
var_declaration : type_specifier declaration_list SEMICOLON{
			outLog<<"var_declaration : type_specifier declaration_list SEMICOLON"<<endl;
			$$=new SymbolInfo("var_declaration","type_specifier declaration_list SEMICOLON");
			setLeaf($3);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			setLine($$);
			insertSymbol($1,$2);
			
			$$->specType=$1->getType();
			
			}
 		 ;
 		 
type_specifier	: INT{
		outLog<<"type_specifier	: INT"<<endl;
		$$=new SymbolInfo("type_specifier","INT");
		setLeaf($1);
		$$->addChild($1);
		setLine($$);
		$$->specType="INT";
		
		
}
 		| FLOAT{
			outLog<<"type_specifier	: FLOAT"<<endl;
			$$=new SymbolInfo("type_specifier","FLOAT");
			setLeaf($1);
			$$->addChild($1);
			setLine($$);
			$$->specType="FLOAT";
			
		}
 		| VOID{
			outLog<<"type_specifier	: VOID"<<endl;
			$$=new SymbolInfo("type_specifier","VOID");
			setLeaf($1);
			$$->addChild($1);
			setLine($$);
			$$->specType="VOID";
			
		}
 		;
 		
declaration_list : declaration_list COMMA ID{
			outLog<<"declaration_list : declaration_list COMMA ID"<<endl;
			$$=new SymbolInfo("declaration_list","declaration_list COMMA ID");
			setLeaf($2);
			setLeaf($3);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			setLine($$);
			int state=0;
			for(int i=0;i<declare.size();i++){
				if($3-> getName()==declare[i]-> getName()){
					error_count++;
					outError<<"Line# "<<lineno<<": Redefinition of variable \'"<<$3-> getName()<<"\'"<<endl;
					state=1;

				}
			}
			if(state==0){
			declare.push_back($3);
			}
			
			
		

		}
 		  | declaration_list COMMA ID LSQUARE CONST_INT RSQUARE{

			outLog<<"declaration_list : declaration_list COMMA ID LSQUARE CONST_INT RSQUARE"<<endl;
			$$=new SymbolInfo("declaration_list","declaration_list COMMA ID LSQUARE CONST_INT RSQUARE");
			setLeaf($2);
			setLeaf($3);
			setLeaf($4);
			setLeaf($5);
			setLeaf($6);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			$$->addChild($4);
			$$->addChild($5);
			$$->addChild($6);
			setLine($$);
			$3->isArray=1;
			$3->ArraySize=stoi($5->getName());
			int state=0;
			for(int i=0;i<declare.size();i++){
				if($3-> getName()==declare[i]-> getName()){
					error_count++;
					outError<<"Line# "<<lineno<<": Redefinition of variable \'"<<$3-> getName()<<"\'"<<endl;
					state=1;

				}
			}
		
			if(state==0){
			declare.push_back($3);
			}
			

		  }
 		  | ID{
			outLog<<"declaration_list : ID"<<endl;
			$$=new SymbolInfo("declaration_list","ID");
			setLeaf($1);
			$$->addChild($1);
			setLine($$);
			declare.push_back($1);
			
		  }
 		  | ID LSQUARE CONST_INT RSQUARE{
			outLog<<"declaration_list : ID LSQUARE CONST_INT RSQUARE"<<endl;
			$$=new SymbolInfo("declaration_list","ID LSQUARE CONST_INT RSQUARE");
			setLeaf($1);
			setLeaf($2);
			setLeaf($3);
			setLeaf($4);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			$$->addChild($4);
			setLine($$);
			$1->isArray=1;
			$1->ArraySize=stoi($3->getName());
			declare.push_back($1);
			
			

		  }
 		  ;
 		  
statements : statement{
			outLog<<"statements : statement  "<<endl;
			$$=new SymbolInfo("statements","statement");
			
			$$->addChild($1);
			setLine($$);
		}
	   | statements statement{
		outLog<<"statements : statements statement"<<endl;
			$$=new SymbolInfo("statements","statements statement");
			
			$$->addChild($1);
			$$->addChild($2);
			setLine($$);

	   }
	   ;
	   
statement : var_declaration{
		outLog<<"statement : var_declaration"<<endl;
		$$=new SymbolInfo("statement","var_declaration");	
		$$->addChild($1);
		setLine($$);
		
			}
	  | expression_statement{
		outLog<<"statement : expression_statement"<<endl;
		$$=new SymbolInfo("statement","expression_statement");
		
		$$->addChild($1);
		setLine($$);

	  }
	  | compound_statement{
		outLog<<"statement : compound_statement"<<endl;
		$$=new SymbolInfo("statement","compound_statement");
		
		$$->addChild($1);
		setLine($$);

	  }
	  | FOR LPAREN expression_statement expression_statement expression RPAREN statement{
		outLog<<"statement : FOR LPAREN expression_statement expression_statement expression RPAREN statement"<<endl;
		

		$$=new SymbolInfo("statement","FOR LPAREN expression_statement expression_statement expression RPAREN statement");
		setLeaf($1);
		setLeaf($2);
		setLeaf($6);
			
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		$$->addChild($5);
		$$->addChild($6);
		$$->addChild($7);
		setLine($$);
		
	  }
	  | IF LPAREN expression RPAREN statement %prec LOWER_THAN_ELSE{
		outLog<<"statement : IF LPAREN expression RPAREN statement"<<endl;
		
		
		$$=new SymbolInfo("statement","IF LPAREN expression RPAREN statement");
		setLeaf($1);
		setLeaf($2);
		setLeaf($4);
			
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		$$->addChild($5);
		
		setLine($$);
		

	  }
	  | IF LPAREN expression RPAREN statement ELSE statement{
		outLog<<"statement : IF LPAREN expression RPAREN statement ELSE statement"<<endl;
		
		$$=new SymbolInfo("statement","IF LPAREN expression RPAREN statement ELSE statement");
		setLeaf($1);
		setLeaf($2);
		setLeaf($4);
		setLeaf($6);
			
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		$$->addChild($5);
		$$->addChild($6);
		$$->addChild($7);
		
		setLine($$);
		

	  }
	  | WHILE LPAREN expression RPAREN statement{
		outLog<<"statement : WHILE LPAREN expression RPAREN statement"<<endl;
		
		$$=new SymbolInfo("statement","WHILE LPAREN expression RPAREN statement");
		setLeaf($1);
		setLeaf($2);
		setLeaf($4);
		
			
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		$$->addChild($5);
		
		setLine($$);
		

	  }
	  | PRINTLN LPAREN ID RPAREN SEMICOLON{
		outLog<<"statement : PRINTLN LPAREN ID RPAREN SEMICOLON"<<endl;
		$$=new SymbolInfo("statement","PRINTLN LPAREN ID RPAREN SEMICOLON");

		setLeaf($1);
		setLeaf($2);
		setLeaf($3);
		setLeaf($4);
		setLeaf($5);
			
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		$$->addChild($5);
	cout<<"LI"<<endl;
		for(int i=0;i<params.size();i++){
			if(params[i]-> getName()==$3-> getName()){
				$3->specType=params[i]->specType;
				$3->stackOffset=params[i]->stackOffset;
				break;
			}
		}
		SymbolInfo* temp=table->LookUp($3->getName());
		if( temp!=nullptr && temp->stackOffset!=0 ){
		$3->stackOffset=temp->stackOffset;
		}
		cout<<"KI"<<endl;
		
		
		setLine($$);

	  }
	  | RETURN expression SEMICOLON{
		outLog<<"statement : RETURN expression SEMICOLON"<<endl;
		$$=new SymbolInfo("statement","RETURN expression SEMICOLON");
		setLeaf($1);
		setLeaf($3);
			
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		setLine($$);
		

	  }
	  ;
	  
expression_statement 	: SEMICOLON{
			outLog<<"expression_statement : expression SEMICOLON 		 "<<endl;
			$$=new SymbolInfo("expression_statement","SEMICOLON");
		setLeaf($1);
		
			
		$$->addChild($1);
		setLine($$);
		

		}			
			| expression SEMICOLON{
				outLog<<"expression_statement : expression SEMICOLON"<<endl;
				$$=new SymbolInfo("expression_statement","expression SEMICOLON");
				setLeaf($2);
				
			
				$$->addChild($1);
				$$->addChild($2);
				setLine($$);
		
			}
			;
	  
variable : ID {
		int status=0;
		outLog<<"variable : ID 	 "<<endl;
		$$=new SymbolInfo("variable","ID");
		setLeaf($1);
		for(int i=0;i<params.size();i++){
			if(params[i]-> getName()==$1-> getName()){
				$1->specType=params[i]->specType;
				$1->stackOffset=params[i]->stackOffset;
				status=1;
				break;
			}
		}
		//cout<<"L"<<endl;
		if($1->specType==""){
			SymbolInfo* temp=table->LookUp($1-> getName());
			if(temp!=nullptr){
				$1->specType=temp->specType;
				status=1;
			}
		}
		if(status==0){
			error_count++;
			outError<<"Line# "<<lineno<<": Undeclared variable \'"<<$1-> getName()<<"\'"<<endl;
		}
		$$->specType=$1->specType;
		SymbolInfo* temp=table->LookUp($1-> getName());
		if(temp!=nullptr && temp->stackOffset!=0){$1->stackOffset=temp->stackOffset;}
		
		cout<<table->current->tableId<<endl;
		cout<<$1->getName()<<" "<<$1->stackOffset<<endl;
		$$->addChild($1);
		setLine($$);
		//cout<<"P"<<endl;


		}		
	 | ID LSQUARE expression RSQUARE{
		int status=0;
		outLog<<"variable : ID LSQUARE expression RSQUARE"<<endl;
		$$=new SymbolInfo("variable","ID LSQUARE expression RSQUARE");
				for(int i=0;i<params.size();i++){
			if(params[i]-> getName()==$1-> getName()){
				$1->specType=params[i]->specType;
				status=1;
				break;
			}
		}
		if($1->specType==""){
			SymbolInfo* temp=table->LookUp($1-> getName());
			if(temp!=nullptr){
				$1->isArray=temp->isArray;
				$1->specType=temp->specType;
				status=1;
			}
		}
		if(status==0){
			error_count++;
			outError<<"Line# "<<lineno<<": Undeclared variable \'"<<$1-> getName()<<"\'"<<endl;
		}
		if($1->isArray!=1){
			error_count++;
			outError<<"Line# "<<lineno<<": \'"<<$1->getName()<<"\' is not an array"<<endl;
		}
		setLeaf($1);
		setLeaf($2);
		setLeaf($4);
		$$->specType=$1->specType;	
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		setLine($$);
		$1->isArray=1;
		SymbolInfo* temp=table->LookUp($1->getName());
		$1->stackOffset=temp->stackOffset;
		checkIndex($3);
		 

	 }
	 ;
	 
expression : logic_expression{
		outLog<<"expression 	: logic_expression	 "<<endl;
		$$=new SymbolInfo("expression","logic_expression");
		$$->specType=$1->specType;	
		$$->addChild($1);
		setLine($$);
		 

 		}	
	   | variable ASSIGNOP logic_expression{
		outLog<<" expression \t: variable ASSIGNOP logic_expression"<<endl;
		$$=new SymbolInfo("expression","variable ASSIGNOP logic_expression");
		setLeaf($2);
		$$->specType=$1->specType;	
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		setLine($$);
		$1->codeValue=$3->codeValue;
		checkAssign($1,$3);
		 
	   } 	
	   ;
			
logic_expression : rel_expression{
		outLog<<"logic_expression : rel_expression 	 "<<endl;
		$$=new SymbolInfo("logic_expression","rel_expression");
			
		$$->addChild($1);
		$$->specType=$1->specType;
		$$->codeValue=$1->codeValue;
		setLine($$);
		 

} 	
		 | rel_expression LOGICOP rel_expression {
			outLog<<"logic_expression : rel_expression LOGICOP rel_expression"<<endl;
			$$=new SymbolInfo("logic_expression","rel_expression LOGICOP rel_expression");
			setLeaf($2);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			setLine($$);
			$$->specType="INT";
			 
		 }	
		 ;
			
rel_expression	: simple_expression {
			outLog<<"rel_expression	: simple_expression "<<endl;
			$$=new SymbolInfo("rel_expression","simple_expression");
			
			$$->addChild($1);
			$$->specType=$1->specType;
			setLine($$);
			 

}
		| simple_expression RELOP simple_expression{
			outLog<<"rel_expression	: simple_expression RELOP simple_expression"<<endl;
			$$=new SymbolInfo("rel_expression","simple_expression RELOP simple_expression");
			setLeaf($2);
			$$->specType="INT";
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			 
			setLine($$);

		}	
		;
				
simple_expression : term {
			outLog<<"simple_expression : term "<<endl;
			$$=new SymbolInfo("simple_expression","term");
			
			$$->specType=$1->specType;
			$$->addChild($1);
			 
			setLine($$);

}
		  | simple_expression ADDOP term {
			outLog<<"simple_expression : simple_expression ADDOP term"<<endl;
			$$=new SymbolInfo("simple_expression","simple_expression ADDOP term");
			setLeaf($2);
			$$->specType=$1->specType;
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			checkSides($1,$3);
			setLine($$);
			 
		  }
		  ;
					
term :	unary_expression{
	outLog<<"term :	unary_expression "<<endl;
	$$=new SymbolInfo("term","unary_expression");
	$$->addChild($1);	
	setLine($$);
	$$->specType=$1->specType;
	$$->isZero=$1->isZero;

	 
}
     |  term MULOP unary_expression{
	outLog<<"term :	term MULOP unary_expression"<<endl;
	$$=new SymbolInfo("term","term MULOP unary_expression");
	setLeaf($2);
	$$->specType=$1->specType;
	$$->addChild($1);
	$$->addChild($2);
	$$->addChild($3);	
	setLine($$);
	
	if($2-> getName()=="*"){
	checkSides($1,$3);	
	}
	else if($2->getName()=="/"){
		checkZero($3);
		checkSides($1,$3);
		
	}
	else{
		
		checkZero($3);
		checkModulus($1,$3);
		checkSides($1,$3);

	}
	 
     }
     ;

unary_expression : ADDOP unary_expression{
				outLog<<"unary_expression : ADDOP unary_expression"<<endl;
				$$=new SymbolInfo("unary_expression","ADDOP unary_expression");
				$$->isZero=$2->isZero;
				
				setLeaf($1);
				$$->specType=$2->specType;	
				$$->addChild($1);
				$$->addChild($2);	
				setLine($$);
				
				
				 
}  
		 | NOT unary_expression{
				outLog<<"unary_expression : NOT unary_expression"<<endl;
				$$=new SymbolInfo("unary_expression","NOT unary_expression");
				$$->specType+$2->specType;
				setLeaf($1);
				$$->isZero=$2->isZero;
				
				$$->addChild($1);
				$$->addChild($2);	
				setLine($$);
				
				 
		 } 
		 | factor{
			outLog<<"unary_expression : factor "<<endl;
				$$=new SymbolInfo("unary_expression","factor");
				$$->specType=$1->specType;
				$$->addChild($1);
				
				$$->isZero=$1->isZero;	
				
				setLine($$);
				
				 
		 } 
		 ;
	
factor	: variable{
	outLog<<"factor	: variable"<<endl;
	$$=new SymbolInfo("factor","variable");

	$$->addChild($1);
	$$->specType=$1->specType;
	setLine($$);
	 
} 
	| ID LPAREN argument_list RPAREN{
		outLog<<"factor	: ID LPAREN argument_list RPAREN  "<<endl;
		$$=new SymbolInfo("factor","ID LPAREN argument_list RPAREN");
		setLeaf($1);
		setLeaf($2);
		setLeaf($4);
		SymbolInfo* temp=table->LookUp($1-> getName());
			if(temp!=nullptr){
				$1->specType=temp->specType;

		}

		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		$$->addChild($4);
		$$->specType=$1->specType;	
		setLine($$);
		if($3->child.size()!=0){
		if($3->child[0]->getName()=="arguments"){
		getArgs($3->child[0]);
			}
		}
		checkArgs($1);
		 

	}
	| LPAREN expression RPAREN{
		outLog<<"factor	: LPAREN expression RPAREN"<<endl;
		$$=new SymbolInfo("factor","LPAREN expression RPAREN");
		setLeaf($1);
		setLeaf($3);
		$$->specType=$2->specType;
		$$->addChild($1);
		$$->addChild($2);
		$$->addChild($3);
		 
		setLine($$);

	}
	| CONST_INT {
		outLog<<"factor	: CONST_INT   "<<endl;
		$$=new SymbolInfo("factor","CONST_INT");
		setLeaf($1);
		$$->specType="INT";
		if($1->getName()=="0"){
			
			$$->isZero=1;
			$1->isZero=1;
		}
		$$->addChild($1);
		$1->codeValue=stoi($1->getName());
		$$->codeValue=$1->codeValue;
		setLine($$);
			
		

	}
	| CONST_FLOAT{
		outLog<<"factor	: CONST_FLOAT"<<endl;
		$$=new SymbolInfo("factor","CONST_FLOAT");
		setLeaf($1);
		$$->specType="FLOAT";
		$$->addChild($1);
		$1->codeValue=stoi($1->getName());
		$$->codeValue=$1->codeValue;
		setLine($$);

	}
	| variable INCOP{
		outLog<<"factor	: variable INCOP"<<endl;
		$$=new SymbolInfo("factor","variable INCOP");
		 
		setLeaf($2);
		

		$$->addChild($1);
		$$->addChild($2);
		$$->specType=$1->specType;
		setLine($$);

	} 
	| variable DECOP{
		outLog<<"factor	: variable DECOP"<<endl;
		$$=new SymbolInfo("factor","variable DECOP");
		setLeaf($2);
		 

		$$->addChild($1);
		$$->addChild($2);
		$$->specType=$1->specType;
		setLine($$);

	}
	;
	
argument_list : arguments{
			outLog<<"argument_list : arguments  "<<endl;
			$$=new SymbolInfo("argument_list","arguments");
			$$->addChild($1);
			setLine($$);
			$$->specType=$1->specType;
			 
}
			  | {
				//cout<<"Hello"<<endl;
				outLog<<"argument_list : "<<endl;
				$$=new SymbolInfo("argument_list","");
				//cout<<"Hi"<<endl;
				 

			  }
			  ;
	
arguments : arguments COMMA logic_expression{
			outLog<<"arguments : arguments COMMA logic_expression"<<endl;
			$$=new SymbolInfo("arguments","arguments COMMA logic_expression");
			setLeaf($2);
			$$->addChild($1);
			$$->addChild($2);
			$$->addChild($3);
			setLine($$);
			$$->specType=$3->specType;
			 
}
	      | logic_expression{
		outLog<<"arguments : logic_expression"<<endl;
		$$=new SymbolInfo("arguments","logic_expression");
		$$->addChild($1);
		setLine($$);
		$$->specType=$1->specType;
		 
		

	      }
	      ;
 

%%
int main(int argc,char *argv[])
{
        if(argc!=2){
		printf("Please provide input file name and try again\n");
		return 0;
	}
        FILE *fp=fopen(argv[1],"r");
	if(fp==NULL)
	{
		printf("Cannot Open Input File.\n");
		exit(1);
	}
	table->EnterScope();
	yyin=fp;
	yyparse();
	
	fclose(yyin);
	
	
	return 0;
}