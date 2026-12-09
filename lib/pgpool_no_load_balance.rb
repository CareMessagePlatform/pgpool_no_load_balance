require "pgpool_no_load_balance/active_record/querying"
require "pgpool_no_load_balance/active_record/relation/query_methods"
require "pgpool_no_load_balance/arel/select_manager"
require "pgpool_no_load_balance/active_record/connection_adapters/postgresql_adapter"
require "pgpool_no_load_balance/active_record/explain_subscriber"
require "pgpool_no_load_balance/railtie" if defined?(::Rails::Railtie)
require "pgpool_no_load_balance/version"

module PgpoolNoLoadBalance
  NLB_COMMENT = '/*NO LOAD BALANCE*/'

  class PostgreSQLAdapterMissing < StandardError; end

  def self.force
    previous = Thread.current[:pgpool_nlb_force]
    Thread.current[:pgpool_nlb_force] = true
    yield
  ensure
    Thread.current[:pgpool_nlb_force] = previous
  end

  def self.force?
    !!Thread.current[:pgpool_nlb_force]
  end

  def self.setup!
    unless defined?(::ActiveRecord::ConnectionAdapters::PostgreSQLAdapter)
      raise PostgreSQLAdapterMissing, "No postgresql adapter specified by 'config/database.yml', or 'ActiveRecord::Base.establish_connection' method is not called."
    end
    ::ActiveRecord::Base.extend PgpoolNoLoadBalance::ActiveRecord::Querying
    ::ActiveRecord::Relation.prepend PgpoolNoLoadBalance::ActiveRecord::QueryMethods
    ::ActiveRecord::Relation::VALID_UNSCOPING_VALUES << :pgpool_nlb
    ::Arel::SelectManager.include PgpoolNoLoadBalance::Arel::SelectManager
    ::ActiveRecord::ConnectionAdapters::PostgreSQLAdapter.prepend PgpoolNoLoadBalance::ActiveRecord::ConnectionAdapters::PostgreSQLAdapter
    explain_subscriber.prepend PgpoolNoLoadBalance::ActiveRecord::ExplainSubscriber
  end

  def self.explain_subscriber
    if defined?(::ActiveRecord::ExplainRegistry::Subscriber)
      ::ActiveRecord::ExplainRegistry::Subscriber
    else
      ::ActiveRecord::ExplainSubscriber
    end
  end
end
