import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { apiRequest } from '../api'
import { useLocale } from '../i18n'
import Icon from '../components/Icon'
import './PublicArticles.css'

function listFromPayload(payload) {
  if (Array.isArray(payload?.data)) return payload.data
  if (Array.isArray(payload?.data?.data)) return payload.data.data
  return []
}

function formatDate(value, language) {
  if (!value) return '—'
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return '—'

  return date.toLocaleDateString(language === 'ar' ? 'ar-EG' : 'en-GB', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  })
}

function ArticleSource({ article }) {
  const source = article.doctor
    ? `${article.doctor.name}${article.doctor.specialty ? ` · ${article.doctor.specialty}` : ''}`
    : article.hospital?.name

  if (!source) return null

  return <span className="public-article-source"><Icon name={article.doctor ? 'stethoscope' : 'building'} size={15} />{source}</span>
}

export default function PublicArticles() {
  const { language, t } = useLocale()
  const [articles, setArticles] = useState([])
  const [status, setStatus] = useState('loading')
  const [error, setError] = useState('')

  useEffect(() => {
    const controller = new AbortController()

    apiRequest('/api/public/articles', { signal: controller.signal })
      .then((payload) => {
        setArticles(listFromPayload(payload))
        setStatus('ready')
      })
      .catch((requestError) => {
        if (requestError.name === 'AbortError') return
        setError(requestError.message || 'Articles could not be loaded.')
        setStatus('error')
      })

    return () => controller.abort()
  }, [])

  return (
    <main className="public-articles" dir={language === 'ar' ? 'rtl' : 'ltr'}>
      <header className="public-articles-header">
        <Link className="public-articles-brand" to="/" aria-label={t('DANNA home')}>
          <span className="public-articles-brand-mark"><img src="/dhana-logo-removebg-preview.png" alt="" /></span>
          <span><strong>DANNA</strong><small>{t('Neonatal care knowledge')}</small></span>
        </Link>
        <Link className="public-articles-home-link" to="/">
          <Icon name="chevronLeft" size={17} />
          {t('Back to home')}
        </Link>
      </header>

      <section className="public-articles-intro" aria-labelledby="articles-heading">
        <div>
          <span className="public-articles-kicker">{t('DANNA knowledge')}</span>
          <h1 id="articles-heading">{t('Articles for brighter beginnings')}</h1>
          <p>{t('Practical neonatal guidance from the doctors and hospitals caring for families.')}</p>
        </div>
        <span className="public-articles-rule" aria-hidden="true" />
      </section>

      {status === 'loading' && (
        <section className="public-article-grid" aria-label={t('Loading articles')} aria-busy="true">
          {Array.from({ length: 6 }, (_, index) => <div className="public-article-skeleton" key={index} />)}
        </section>
      )}

      {status === 'error' && (
        <section className="public-article-state" role="alert">
          <Icon name="alertCircle" size={26} />
          <h2>{t('Articles could not be loaded.')}</h2>
          <p>{t(error)}</p>
          <button type="button" onClick={() => window.location.reload()}>{t('Retry')}</button>
        </section>
      )}

      {status === 'ready' && articles.length === 0 && (
        <section className="public-article-state">
          <Icon name="fileCheck" size={26} />
          <h2>{t('No published articles yet')}</h2>
          <p>{t('New guidance from DANNA doctors and hospitals will appear here.')}</p>
        </section>
      )}

      {status === 'ready' && articles.length > 0 && (
        <section className="public-article-grid" aria-label={t('Published articles')}>
          {articles.map((article) => (
            <article className="public-article-card" key={article.slug}>
              <div className="public-article-card-top">
                <span>{t('Published')}</span>
                <time dateTime={article.published_at}>{formatDate(article.published_at, language)}</time>
              </div>
              <h2><Link to={`/articles/${encodeURIComponent(article.slug)}`}>{article.title}</Link></h2>
              <p>{article.excerpt || article.body?.split(/\n+/)[0]}</p>
              <div className="public-article-card-footer">
                <ArticleSource article={article} />
                <Link className="public-article-read-link" to={`/articles/${encodeURIComponent(article.slug)}`}>
                  {t('Read article')} <Icon name="arrowRight" size={16} />
                </Link>
              </div>
            </article>
          ))}
        </section>
      )}
    </main>
  )
}
