class UpdateQuestionAnswersTable < ActiveRecord::Migration[8.0]
  def change
    remove_column :question_answers, :option_ids, :jsonb

    add_column :question_answers, :option_id, :bigint  # For radio/selection (single option)
    add_column :question_answers, :options_id, :bigint, array: true, default: [] # For checkboxes (multiple options)
    
    add_column :question_answers, :all_options, :bigint, array: true, default: [] # Store all available options for the question
  end
end
