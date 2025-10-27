#pragma once

#include <cdk/ast/expression_node.h>

namespace udf {

  class tensor_dim_node:public cdk::expression_node {
    cdk::expression_node *_tensor;
    cdk::expression_node *_position;

  public:
    tensor_dim_node(int lineno, cdk::expression_node *tensor, cdk::expression_node *position) :
        cdk::expression_node(lineno), _tensor(tensor), _position(position) {
    }

  public:
    cdk::expression_node *position() {
      return _position;
    }

    cdk::expression_node *tensor() {
      return _tensor;
    }

    void accept(basic_ast_visitor *sp, int level) {
        sp->do_tensor_dim_node(this, level); 
    }
  };

} // udf