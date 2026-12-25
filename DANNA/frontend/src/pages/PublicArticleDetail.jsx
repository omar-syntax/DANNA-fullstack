import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { apiRequest } from '../api'
import { useLocale } from '../i18n'
import Icon from '../components/Icon'
import './PublicArticles.css'

function formatDate(value, language) {
  if (!value) return '—'
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return '—'

  return date.toLocaleDateString(language === 'ar' ? 'ar-EG' : 'en-GB', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  })
}

export default function PublicArticleDetail() {
  const { slug } = useParams()
  const { language, t } = useLocale()
  const [article, setArticle] = useState(null)
  const [status, setStatus] = useState('loading')
  const [error, setError] = useState('')

  useEffect(() => {
    const controller = new AbortController()

    apiRequest(`/api/public/articles/${encodeURIComponent(slug)}`, { signal: controller.signal })
      .then((payload) => {
        if (!payload?.data?.title) throw new Error('Article unavailable.')
        setArticle(payload.data)
        setStatus('ready')
      })
      .catch((requestError) => {
        if (requestError.name === 'AbortError') return
        setError(requestError.message || 'Article unavailable.')
        setStatus('error')
      })

    return () => controller.abort()
  }, [slug])

  const source = article?.doctor
    ? `${article.doctor.name}${article.doctor.specialty ? ` · ${article.doctor.specialty}` : ''}`
    : article?.hospital?.name

  return (
    <main className="public-articles public-article-detail" dir={language === 'ar' ? 'rtl' : 'ltr'}>
      <header className="public-articles-header">
        <Link className="public-articles-brand" to="/" aria-label={t('DANNA home')}>
          <span className="public-articles-brand-mark"><img src="/dhana-logo-removebg-preview.png" alt="" /></span>
          <span><strong>DANNA</strong><small>{t('Neonatal care knowledge')}</small></span>
        </Link>
        <Link className="public-articles-home-link" to="/articles">
          <Icon name="chevronLeft" size={17} />
          {t('Back to articles')}
        </Link>
      </header>

      {status === 'loading' && <div className="public-article-detail-skeleton" aria-label={t('Loading article')} aria-busy="true" />}

      {status === 'error' && (
        <section className="public-article-state" role="alert">
          <Icon name="alertCircle" size={26} />
          <h1>{t('Article unavailable.')}</h1>
          <p>{t(error)}</p>
          <Link className="public-article-state-link" to="/articles">{t('Return to articles')}</Link>
        </section>
      )}

      {status === 'ready' && article && (
        <article className="public-article-detail-content">
          <div className="public-article-detail-meta">
            <span>{t('Published')}</span>
            <time dateTime={article.published_at}>{formatDate(article.published_at, language)}</time>
          </div>
          <h1>{article.title}</h1>
          {article.excerpt && <p className="public-article-lede">{article.excerpt}</p>}
          <div className="public-article-attribution">
            <Icon name={article.doctor ? 'stethoscope' : 'building'} size={18} />
            <span><small>{t('Source')}</small><strong>{source || t('DANNA care team')}</strong></span>
          </div>
          <div className="public-article-body">
            {article.body.split(/\n{2,}/).map((paragraph, index) => <p key={index}>{paragraph}</p>)}
          </div>
          <Link className="public-article-return" to="/articles">
            <Icon name="chevronLeft" size={17} />
            {t('Return to articles')}
          </Link>
        </article>
      )}
    </main>
  )
}
