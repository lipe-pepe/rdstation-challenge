require 'sidekiq'
require 'sidekiq/cron/job'

return if Rails.env.test?

Sidekiq::Cron::Job.create(
  name: 'Mark abandoned carts every 30 minutes',
  cron: '*/30 * * * *', # each 30 minutes
  class: 'MarkCartsAsAbandonedJob'
)

Sidekiq::Cron::Job.create(
  name: 'Destroy abandoned carts every 30 minutes',
  cron: '0 0,12 * * *', # each 12 hours
  class: 'RemoveAbandonedCartsJob'
)
