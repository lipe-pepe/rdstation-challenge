require 'sidekiq'
require 'sidekiq/cron/job'

Sidekiq::Cron::Job.create(
  name: 'Mark abandoned carts every 30 minutes',
  cron: '*/30 * * * *', # each 30 minutes
  class: 'MarkCartsAsAbandonedJob'
)
