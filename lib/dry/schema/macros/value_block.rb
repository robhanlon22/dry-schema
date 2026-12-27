# frozen_string_literal: true

module Dry
  module Schema
    module Macros
      # A block may combine declarations using logical operators. Each operand
      # starts with the enclosing type, never the previous operand's type.
      # @api private
      class ValueBlock < Value
        def value(...) = branch.value(...)
        def filled(...) = branch.filled(...)
        def maybe(...) = branch.maybe(...)
        def hash(...) = branch.hash(...)
        def schema(...) = branch.schema(...)
        def each(...) = branch.each(...)
        def array(...) = branch.array(...)

        def evaluate(&)
          rule = instance_exec(&)
          inferred = inferred_type(rule)
          type(inferred) if inferred
          rule
        end

        private

        def branch
          scoped_value(schema_dsl.types.fetch(name), chain: false)
        end

        def explicit_scalar?(type)
          custom_type? && !type.respond_to?(:of) && !type.respond_to?(:schema)
        end

        def inferred_type(rule)
          case rule
          when DSL
            rule.schema_dsl.types.fetch(name)
          when ::Dry::Logic::Operations::Binary
            left = inferred_type(rule.left)
            right = inferred_type(rule.right)
            return left || right unless left && right
            return left if left == right

            original = schema_dsl.types.fetch(name)
            return original if explicit_scalar?(original)

            schema_dsl.compose_types(rule, left, right)
          end
        end
      end
    end
  end
end
