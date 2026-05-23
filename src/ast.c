#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ast.h"

TreeNode* createNode(const char *name, int line, int isTerminal) {
    TreeNode *node = (TreeNode *)malloc(sizeof(TreeNode));
    node->name = strdup(name);
    node->line = line;
    node->isTerminal = isTerminal;
    node->isEpsilon = 0;
    node->value = NULL;
    node->firstChild = NULL;
    node->nextSibling = NULL;
    return node;
}

TreeNode* createTerminalNode(const char *name, int line, const char *value) {
    TreeNode *node = createNode(name, line, 1);
    if (value != NULL) {
        node->value = strdup(value);
    }
    return node;
}

void addChild(TreeNode *parent, TreeNode *child) {
    if (parent == NULL || child == NULL) return;
    if (child->isEpsilon) {
        freeTree(child);
        return;
    }
    /* 追加到孩子链表末尾 */
    if (parent->firstChild == NULL) {
        parent->firstChild = child;
    } else {
        TreeNode *sib = parent->firstChild;
        while (sib->nextSibling != NULL) {
            sib = sib->nextSibling;
        }
        sib->nextSibling = child;
    }
}

static void printIndent(int depth) {
    int i;
    for (i = 0; i < depth; i++) {
        printf("  ");
    }
}

void printTree(TreeNode *node, int depth) {
    if (node == NULL) return;

    printIndent(depth);

    if (node->isTerminal) {
        /* 终结符（词法单元） */
        if (node->value != NULL) {
            printf("%s: %s\n", node->name, node->value);
        } else {
            printf("%s\n", node->name);
        }
    } else {
        /* 非终结符（语法单元） */
        printf("%s (%d)\n", node->name, node->line);
    }

    /* 递归打印所有孩子 */
    TreeNode *child = node->firstChild;
    while (child != NULL) {
        printTree(child, depth + 1);
        child = child->nextSibling;
    }
}

void freeTree(TreeNode *node) {
    if (node == NULL) return;
    TreeNode *child = node->firstChild;
    while (child != NULL) {
        TreeNode *next = child->nextSibling;
        freeTree(child);
        child = next;
    }
    free(node->name);
    if (node->value != NULL) {
        free(node->value);
    }
    free(node);
}
