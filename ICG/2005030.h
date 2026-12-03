#ifndef SYMBOL_H
#define SYMBOL_H

#include<iostream>
#include<fstream>
#include <string>
#include<vector>


using namespace std;




class SymbolInfo
{
private:
    string name;
    string type;
 

public:
    SymbolInfo *SymbolPointer;
    bool Leaf;
    string specType;
    vector<SymbolInfo*> child;
    vector<SymbolInfo*> parameterList;
    int startLine=1;
    int endLine=1;
    int position = 0;
    int isFunct=0;
    int isZero=0;
    int isArray=0;
    int stackOffset=0;
    string var_name;
    int codeValue=0;
    int ArraySize=0;

    SymbolInfo(string name = " ", string type = " ", SymbolInfo *Pointer = nullptr)
    {
        this->name = name;
        this->type = type;
        SymbolPointer = Pointer;
        this->Leaf=false;
        
    }

    ~SymbolInfo()
    {
        delete SymbolPointer;
    }

    string getName()
    {
        return this->name;
    }

    void setName(string name)
    {
        this->name = name;
    }

    string getType()
    {
        return this->type;
    }

    void setType(string type)
    {
        this->type = type;
    }
    void addChild(SymbolInfo* symbol){
        child.push_back(symbol);
    }
    void printChild(){
        for(int i=0;i<child.size();i++){
            cout<<child[i]->getName()<<endl;
        }
    }
    vector<SymbolInfo*> getChild(){
        return child;
    }
    void isLeaf(bool a){
       this->Leaf=a;
    }
    void setStartLine(int a){
        this->startLine=a;   
    }
    void setEndLine(int a){
        this->endLine=a;
    }
    int sLine(){
        if(child[0]->Leaf==true){
            return child[0]->startLine;
        }
        else{
            return child[0]->sLine();
        }
    }
        int eLine(){
        if(child[child.size()-1]->Leaf==true){
            return child[child.size()-1]->endLine;
        }
        else{
            return child[child.size()-1]->eLine();
        }
    }
    
};

class Creation{

public:
SymbolInfo *CreateNode(string name, string type, SymbolInfo *next = NULL)
{
    SymbolInfo *temp = new SymbolInfo;
    temp->setName(name);
    temp->setType(type);
    temp->SymbolPointer = next;
    return temp;
}
};

class ScopeTable
{
public:
    int tableSize;
    ScopeTable *parentScope;
    string tableId;
    SymbolInfo **HashTable;
    bool global = false;
    int childCount = 0;

    ScopeTable(int n = 1, ScopeTable *parentPointer = nullptr, string tableId = " ")
    {
        tableSize = n;
        HashTable = new SymbolInfo *[n];
        for (int i = 0; i < tableSize; i++)
        {
            HashTable[i] = new SymbolInfo;
        }
        parentScope = parentPointer;
        this->tableId = tableId;
    }

    ~ScopeTable()
    {

        for (int i = 0; i < tableSize; i++)
        {
            delete HashTable[i];
        }
        delete[] HashTable;
    }

    unsigned long long hash(const string strName)
    {

        const unsigned char *str = reinterpret_cast<const unsigned char *>(strName.c_str());
        {
            unsigned long long hash = 0;
            int c;

            while (c = *str++)
            {
                hash = c + (hash << 6) + (hash << 16) - hash;

            }

            return hash%tableSize;
        }
    }

    void setGlobal()
    {
        global = true;
    }

    SymbolInfo *FindThisScope(string str)
    {
        int hashValue = hash(str);
        SymbolInfo *temp = HashTable[hashValue];

        if (temp->getName() == " ")
        {

            return nullptr;
        }
        else
        {
            while (temp != nullptr)
            {
                if (temp->getName() == str)
                {
                    return temp;
                }
                temp = temp->SymbolPointer;
            }
        }
        return nullptr;
    }

    SymbolInfo *FindSimple(string str)
    {
        int hashValue = hash(str);
        SymbolInfo *temp = HashTable[hashValue];

        if (temp->getName() == " ")
        {

            return nullptr;
        }
        else
        {
            while (temp != nullptr)
            {
                if (temp->getName() == str)
                {
                    return temp;
                }
                temp = temp->SymbolPointer;
            }
        }
        return nullptr;
    }

    bool Insert(string name, string type,vector<SymbolInfo*> parameter,int F=0,string type2="",int offset=0)
    {
        SymbolInfo *temp = FindSimple(name);
        
        Creation tempC;
        int hashValue = hash(name);
        int pos = 1;
        if (temp == nullptr)
        {
            if (HashTable[hashValue]->getName() == " ")
            {

                HashTable[hashValue]->setName(name);
                HashTable[hashValue]->setType(type);
                HashTable[hashValue]->isFunct=F;
                HashTable[hashValue]->position = 1;
                HashTable[hashValue]->parameterList=parameter;
                HashTable[hashValue]->specType=type2;
                HashTable[hashValue]->stackOffset=offset;
            }
            else
            {


                SymbolInfo *temp1 = HashTable[hashValue];
                pos = 2;
                while (temp1->SymbolPointer != nullptr)
                {
                    temp1 = temp1->SymbolPointer;
                    pos++;
                }
                temp1->SymbolPointer = tempC.CreateNode(name, type, nullptr);
                temp1->SymbolPointer->position = pos;
                temp1->SymbolPointer->isFunct=F;
                temp1->SymbolPointer->parameterList=parameter;
                temp1->SymbolPointer->specType=type2;
                temp1->SymbolPointer->stackOffset=offset;
            }

            return true;
        }
        else
        {
            return false;
        }
    }

    bool deleteObject(string name)
    {
        int hashValue = hash(name);
        SymbolInfo *temp = HashTable[hashValue];

        if (FindSimple(name) == nullptr)
        {
            return false;
        }

        else if (temp->getName() == " ")
        {

            return false;
        }
        else if (temp->getName() != " " && temp->SymbolPointer == nullptr)
        {
            HashTable[hashValue]->setName(" ");
            HashTable[hashValue]->setType(" ");


            return true;
        }
        else
        {
            if (HashTable[hashValue]->getName() == name)
            {
                if (HashTable[hashValue]->SymbolPointer != nullptr)
                {
                    HashTable[hashValue] = HashTable[hashValue]->SymbolPointer;
                }


                SymbolInfo *temp1 = HashTable[hashValue];
                while (temp1 != nullptr)
                {
                    temp1->position = temp1->position - 1;
                    temp1 = temp1->SymbolPointer;
                }
                return true;
            }
            else
            {
                int posit;
                while (temp != nullptr)
                {
                    if (temp->SymbolPointer->getName() == name)
                    {
                        posit = temp->SymbolPointer->position;
                        temp->SymbolPointer = temp->SymbolPointer->SymbolPointer;
                        SymbolInfo *temp2 = temp->SymbolPointer;
                        while (temp2 != nullptr)
                        {
                            temp2->position = temp2->position - 1;
                            temp2 = temp2->SymbolPointer;
                        }
                        break;
                    }
                    temp = temp->SymbolPointer;
                }

                return true;
            }
        }
    }



    void printScopeTable(ofstream &outputFile)
    {
        for (int i = 0; i < tableSize; i++)
        {
            if (HashTable[i]->getName() == " ")
            {
                //cout <<"\t"<<i + 1 << endl;
            }
            else
            {
                if(HashTable[i]->isFunct==0){
                outputFile <<"\t" << i + 1 
                           << "--> "
                           << "<" << HashTable[i]->getName() << "," << HashTable[i]->getType() << ">";
                }
                else{
                      outputFile <<"\t" << i + 1
                           << "--> "
                           << "<" << HashTable[i]->getName() << ","<<"FUNCTION,"<< HashTable[i]->getType() << ">";
                    
                }
                SymbolInfo *temp = HashTable[i]->SymbolPointer;
                while (temp != nullptr)
                {
                   if(temp->isFunct==0){
                    outputFile<< " <" << temp->getName() << "," << temp->getType() << ">";
                    
                   }
                   else{
                       outputFile<< " <" << temp->getName() << ","<<"FUNCTION," << temp->getType() << ">";
                    
                   }
                   temp = temp->SymbolPointer;
                }
                
                outputFile << endl;
            }
        }
    }
};

class SymbolTable
{
public:
    ScopeTable *current;
    int bucketSize;
    int size;
    int tableCount=1;

    SymbolTable(int n = 1)
    {
        bucketSize = n;
        current = nullptr;
        size = 0;
    }

    ~SymbolTable()
    {
        while (current != nullptr)
        {
            ScopeTable *temp = current;
            current = current->parentScope;
            delete temp;
        }
        size = 0;
    }

    void EnterScope()
    {
        if (size == 0)
        {
            current = new ScopeTable(bucketSize, nullptr, "1");
            current->setGlobal();
            size++;
        }
        else
        {

            current->childCount = current->childCount + 1;
            tableCount++;
            current = new ScopeTable(bucketSize, current, to_string(tableCount));
            size++;

        }
    }

    void ExitScope()
    {
        if (size == 1)
        {
            //cout <<"\tScopeTable# 1 cannot be deleted" << endl;

        }
        else
        {
            ScopeTable *temp = current->parentScope;

            delete current;
            current = temp;
            size--;
        }
    }

    bool Insert(string str, string type,vector<SymbolInfo*> p, int F=0,string type2="",int offset=0)
    {
        bool success = current->Insert(str, type,p,F,type2,offset);
        return success;
    }

    bool Remove(string str)
    {
        bool success = current->deleteObject(str);
        return success;
    }

    SymbolInfo *LookUp(string str)
    {
        ScopeTable *temp = current;
        while (temp != nullptr)
        {
            SymbolInfo *success = temp->FindThisScope(str);
            if (success != nullptr)
            {
                return success;
            }
            else
            {
                temp = temp->parentScope;
            }
        }

        return nullptr;
    }

    void printCurrentScope(ofstream &outputFile)
    {

        current->printScopeTable(outputFile);
    }

    void printAllScope(ofstream &outputFile)
    {
        ScopeTable *temp = current;

        while (temp != nullptr)
        {
            outputFile <<"\tScopeTable# " << temp->tableId << endl;
            temp->printScopeTable(outputFile);
            temp = temp->parentScope;
        }
    }

    string getScopeNumber(SymbolInfo* str){
        ScopeTable *temp=current;
        while (temp != nullptr)
        {
            SymbolInfo *success = temp->FindThisScope(str->getName());
            if (success != nullptr)
            {
                return temp->tableId;
            }
            else
            {
                temp = temp->parentScope;
                
            }
        }

        return " ";
        
    }
};



#endif // SYMBOL_H
