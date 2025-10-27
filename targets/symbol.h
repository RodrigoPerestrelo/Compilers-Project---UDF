#pragma once

#include <string>
#include <memory>
#include <cdk/types/basic_type.h>

namespace udf {

  class symbol {
    int _qualifier;
    std::shared_ptr<cdk::basic_type> _type;
    std::vector<std::shared_ptr<cdk::basic_type>> _argument_types;
    std::string _name;

    bool _constant;
    bool _initialized; // initialized?
    int _offset = 0; // 0 (zero) means global variable/function
    bool _function; // false for variables
    bool _forward = false;
    long _value; // hack!

  public: //TODO retirar campos desnecessários
    symbol(int qualifier, std::shared_ptr<cdk::basic_type> type, const std::string &name, long value,
         bool initialized, bool function, bool forward = false ) :
      _qualifier(qualifier), _type(type), _name(name), _constant(false),
      _initialized(initialized), _offset(0), _function(function), _forward(forward), _value(value) {
    }

    virtual ~symbol() {
      // EMPTY
    }

    void set_type(std::shared_ptr<cdk::basic_type> t) {
      _type = t;
    }

    std::shared_ptr<cdk::basic_type> type() const {
      return _type;
    }
    int qualifier() const {
      return _qualifier;
    }

    bool constant() const {
      return _constant;
    }

    bool initialized() const {
      return _initialized;
    }

    int offset() const {
      return _offset;
    }

    void set_offset(int offset) {
      _offset = offset;
    }

    bool function() const {
      return _function;
    }

    bool forward() const {
      return _forward;
    }

    bool global() const {
      return _offset == 0;
    }

    const std::vector<std::shared_ptr<cdk::basic_type>> &argument_types() const {
      return _argument_types;
    }

    bool argument_is_typed(size_t ax, cdk::typename_type name) const {
      return _argument_types[ax]->name() == name;
    }

    size_t argument_size(size_t ax) const {
      return _argument_types[ax]->size();
    }

    bool is_typed(cdk::typename_type name) const {
      return _type->name() == name;
    }

    bool isFunction() const {
      return _function;
    }
    
    const std::string &name() const {
      return _name;
    }
    long value() const {
      return _value;
    }
    long value(long v) {
      return _value = v;
    }
    void set_argument_types(const std::vector<std::shared_ptr<cdk::basic_type>> &types) {
        _argument_types = types;
      }
  };  
  
  inline auto make_symbol(int qualifier, std::shared_ptr<cdk::basic_type> type, const std::string &name, long value,
                          bool initialized, bool function, bool forward = false) {
    return std::make_shared<symbol>(qualifier, type, name, initialized, value, function, forward);
  }

} // udf
