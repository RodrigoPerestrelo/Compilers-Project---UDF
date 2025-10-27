#pragma once

#include <cdk/ast/expression_node.h>
#include <cdk/ast/sequence_node.h>

namespace udf {

  class tensor_index_node : public cdk::lvalue_node {
    cdk::expression_node *_base;
    cdk::sequence_node *_indices;

  public:
    tensor_index_node(int lineno, cdk::expression_node *base, cdk::sequence_node *indices)
        : cdk::lvalue_node(lineno), _base(base), _indices(indices) {
    }

  public:
    cdk::expression_node *base() { return _base; }
    cdk::expression_node *index(size_t ix) { return dynamic_cast<cdk::expression_node*>(_indices->node(ix)); }
    cdk::sequence_node *indices() { return _indices; }

    void accept(basic_ast_visitor *sp, int level) override {
      sp->do_tensor_index_node(this, level);
    }
  };

} // udf