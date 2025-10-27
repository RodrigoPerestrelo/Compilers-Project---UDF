#pragma once

#include <cdk/ast/expression_node.h>
#include <cdk/ast/sequence_node.h>
#include <functional>
#include <iostream>

namespace udf {

  class tensor_node: public cdk::expression_node {
    cdk::sequence_node *_cells;
    cdk::sequence_node *_flatten_cells;
    std::vector<size_t> _dimensions;

  public:
    inline tensor_node(int lineno, cdk::sequence_node *cells) :
        cdk::expression_node(lineno), _cells(cells) {   
          _flatten_cells = flatten_cells(cells);
          _dimensions = calculate_dimensions(cells);
      }

    inline tensor_node(int lineno, std::vector<size_t> dimensions) :
        cdk::expression_node(lineno), _dimensions(dimensions) {
    }

  public:
    inline cdk::sequence_node *cells() {
      return _cells;
    }

    inline const std::vector<size_t> &dimensions() const {
      return _dimensions;
    }

    inline cdk::sequence_node *flatten_cells() {
      return _flatten_cells;
    }

    inline std::vector<size_t> calculate_dimensions(cdk::sequence_node *cells_sorted) {
      std::vector<size_t> dimensions;
      if (!cells_sorted || cells_sorted->size() == 0) return dimensions;
  
      // Primeira dimensão é o tamanho da sequência principal
      dimensions.push_back(cells_sorted->size());
  
      // Encontrar as dimensões dos elementos internos recursivamente
      auto first_element = cells_sorted->node(0);
      if (auto tensor = dynamic_cast<udf::tensor_node*>(first_element)) {
          // Se for um tensor, pegar as suas dimensões
          auto tensor_dims = tensor->dimensions();
          dimensions.insert(dimensions.end(), tensor_dims.begin(), tensor_dims.end());
      } 
      else if (auto seq = dynamic_cast<cdk::sequence_node*>(first_element)) {
          // Se for outra sequência, chamar recursivamente
          auto inner_dims = calculate_dimensions(seq);
          dimensions.insert(dimensions.end(), inner_dims.begin(), inner_dims.end());
      } 
      else {
          // Elemento escalar
      }
  
      return dimensions;
    }

    static cdk::sequence_node *flatten_cells(cdk::sequence_node *cells) {
      cdk::sequence_node *result = new cdk::sequence_node(cells->lineno());

      std::function<void(cdk::basic_node *)> flatten =
          [&](cdk::basic_node *n) {
              if (auto tensor = dynamic_cast<udf::tensor_node *>(n)) {
                  if (tensor->cells())
                      flatten(tensor->cells());
              }
              else if (auto seq = dynamic_cast<cdk::sequence_node *>(n)) {
                  for (auto child : seq->nodes()) {
                      flatten(child);
                  }
              }
              else {
                  result->nodes().push_back(n);
              }
          };

      flatten(cells);
      return result;
    }
    
    inline void accept(basic_ast_visitor *sp, int level) {
      sp->do_tensor_node(this, level);
    }

  }; // class tensor_node

} // udf