#ifndef SYMBOL_H
#define SYMBOL_H

#include<iostream>
#include<fstream>
#include <string>


using namespace std;


ofstream outputFile;

class SymbolInfo
{
private:
    string name;
    string type;

public:
    SymbolInfo *SymbolPointer;
    int position = 0;

    SymbolInfo(string name = " ", string type = " ", SymbolInfo *Pointer = nullptr)
    {
        this->name = name;
        this->type = type;
        SymbolPointer = Pointer;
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
};

SymbolInfo *CreateNode(string name, string type, SymbolInfo *next = NULL)
{
    SymbolInfo *temp = new SymbolInfo;
    temp->setName(name);
    temp->setType(type);
    temp->SymbolPointer = next;
    return temp;
}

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

    bool Insert(string name, string type)
    {
        SymbolInfo *temp = FindSimple(name);
        int hashValue = hash(name);
        int pos = 1;
        if (temp == nullptr)
        {
            if (HashTable[hashValue]->getName() == " ")
            {
                HashTable[hashValue]->setName(name);
                HashTable[hashValue]->setType(type);
                HashTable[hashValue]->position = 1;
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
                temp1->SymbolPointer = CreateNode(name, type, nullptr);
                temp1->SymbolPointer->position = pos;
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
                cout <<"\t"<<i + 1 << endl;
                outputFile <<"\t"<< i + 1 << endl;
            }
            else
            {
                cout <<"\t"<< i + 1 << " "
                     << "--> "
                     << "(" << HashTable[i]->getName() << "," << HashTable[i]->getType() << ")";
                outputFile <<"\t" << i + 1 << " "
                           << "--> "
                           << "(" << HashTable[i]->getName() << "," << HashTable[i]->getType() << ")";
                SymbolInfo *temp = HashTable[i]->SymbolPointer;
                while (temp != nullptr)
                {
                    cout << " --> "
                         << "(" << temp->getName() << "," << temp->getType() << ")";
                    outputFile << " --> "
                               << "(" << temp->getName() << "," << temp->getType() << ")";
                    temp = temp->SymbolPointer;
                }
                cout << endl;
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
            current = new ScopeTable(bucketSize, current, current->tableId + "." + to_string(current->childCount));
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

    bool Insert(string str, string type)
    {
        bool success = current->Insert(str, type);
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
};



#endif // SYMBOL_H
