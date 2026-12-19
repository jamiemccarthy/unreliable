# frozen_string_literal: true

class Dream < ActiveRecord::Base
  belongs_to :dreamer, optional: true
end
