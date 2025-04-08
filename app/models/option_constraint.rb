class OptionConstraint < ApplicationRecord
  belongs_to :source_option, class_name: 'Option'
  belongs_to :target_option, class_name: 'Option'

  validates :source_option_id, uniqueness: { scope: :target_option_id }

  enum :constraint_type, { requires: "requires", excludes: "excludes" }
  validates :constraint_type, presence: true

  # Helper method to check constraint satisfaction
  def satisfied?(selected_option_ids)
    case constraint_type
    when OptionConstraint.constraint_types[:requires]
      !selected_option_ids.include?(source_option_id) || selected_option_ids.include?(target_option_id)
    when OptionConstraint.constraint_types[:excludes]
      !selected_option_ids.include?(source_option_id) || !selected_option_ids.include?(target_option_id)
    else
      true
    end
  end
end