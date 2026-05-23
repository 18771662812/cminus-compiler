#ifndef AST_H
#define AST_H

typedef struct TreeNode {
    char *name;              /* 语法单元/词法单元名称 */
    int line;                /* 行号（非终结符有意义） */
    int isTerminal;          /* 1=终结符(叶), 0=非终结符 */
    int isEpsilon;           /* 1=ε产生式（输出时不打印） */
    char *value;             /* 额外信息: ID→标识符名, TYPE→int/float, INT→十进制值, FLOAT→值 */
    struct TreeNode *firstChild;
    struct TreeNode *nextSibling;
} TreeNode;

TreeNode* createNode(const char *name, int line, int isTerminal);
TreeNode* createTerminalNode(const char *name, int line, const char *value);
void addChild(TreeNode *parent, TreeNode *child);
void printTree(TreeNode *node, int depth);
void freeTree(TreeNode *node);

#endif
