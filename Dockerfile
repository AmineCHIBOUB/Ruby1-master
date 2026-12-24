FROM ruby:3.4.1-slim AS base
WORKDIR /rails
ENV RAILS_ENV=production BUNDLE_DEPLOYMENT=1 BUNDLE_PATH=/usr/local/bundle BUNDLE_WITHOUT=development:test

FROM base AS construction
RUN apt-get update -qq && apt-get install --no-install-recommends -y build-essential git pkg-config libyaml-dev
COPY src/Gemfile src/Gemfile.lock ./
RUN bundle install
COPY src/ ./
RUN SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile

FROM base
COPY --from=construction /usr/local/bundle /usr/local/bundle
COPY --from=construction /rails /rails
RUN useradd --system --create-home rails && mkdir -p log storage tmp && chown -R rails db log storage tmp
USER rails
# prépare la base avant de lancer le serveur
ENTRYPOINT ["/rails/bin/docker-entrypoint"]
EXPOSE 3000
CMD ["./bin/rails", "server", "-b", "0.0.0.0"]
