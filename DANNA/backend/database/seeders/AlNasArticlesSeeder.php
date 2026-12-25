<?php

namespace Database\Seeders;

use App\Models\Article;
use Illuminate\Database\Seeder;

class AlNasArticlesSeeder extends Seeder
{
    public function run(): void
    {
        $articles = [
            [
                'title' => 'Rare congenital gastrointestinal condition',
                'excerpt' => 'An 11-month-old infant underwent successful surgery for a rare congenital gastrointestinal condition.',
                'published_at' => '2026-04-13 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/3-rare-congenital-gastrointestinal-condition',
                'body' => <<<'BODY'
An 11-month-old infant suffering from a rare congenital gastrointestinal condition characterized by the absence of nerve cells at the end of the rectum successfully underwent a highly precise surgical intervention at Al Nas Hospital.

The affected segment was completely removed using advanced techniques. The hospital reported a safe recovery from surgery and the promise of a normal, healthy life ahead.
BODY,
            ],
            [
                'title' => 'A Chance Before Birth',
                'excerpt' => 'Early fetal diagnosis and advanced care gave Talia a healthy start to life.',
                'published_at' => '2026-04-13 10:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/2-a-chance-before-birth',
                'body' => <<<'BODY'
Talia Mohamed was diagnosed before birth through Al Nas Hospital's fetal diagnosis program. The hospital team was then able to provide the care she needed and give her a healthy start to life.

The story highlights the value of early diagnosis, specialized care, and continued support for children and their families.
BODY,
            ],
            [
                'title' => 'First Leadless Pacemaker',
                'excerpt' => 'Al Nas Hospital announced Egypt\'s first successful AVEIR VR leadless pacemaker implantation.',
                'published_at' => '2026-05-06 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/5-first-leadless-pacemaker',
                'body' => <<<'BODY'
Al Nas Hospital announced the first successful implantation in Egypt, and one of the first globally, of the AVEIR VR Leadless Pacemaker.

The hospital described the technology as an important development in heart-rhythm management and credited its medical team and advanced facilities for bringing the innovation to patients.
BODY,
            ],
            [
                'title' => 'Latest technology',
                'excerpt' => 'A story of diabetes follow-up, awareness, and technology supporting a young patient.',
                'published_at' => '2026-05-10 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/7-latest-technology',
                'body' => <<<'BODY'
Farida is a young girl living with diabetes and facing each day with strength. Al Nas Hospital shares her story to highlight the importance of follow-up care, awareness, and technology that can make daily life safer and easier.

Her journey reflects the hope created by coordinated support for children and families living with diabetes.
BODY,
            ],
            [
                'title' => 'A New Chance at Life',
                'excerpt' => 'A burn-care story of recovery after respiratory crises and repeated kidney failure.',
                'published_at' => '2026-05-10 10:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/11-a-new-chance-at-life',
                'body' => <<<'BODY'
Marcel was admitted to Al Nas Hospital after severe burns changed her life. During her treatment, she experienced repeated respiratory crises and kidney failure.

With the strength of the medical team and Marcel's determination, she reached 90% recovery. Her story reflects the hospital's commitment to giving critically ill patients a new chance at life.
BODY,
            ],
            [
                'title' => 'From Crisis to Cure: A Liver Transplant Miracle',
                'excerpt' => 'A patient story from Al Nas Hospital highlighting the hope made possible through liver transplantation care.',
                'published_at' => '2026-05-10 11:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/13-from-crisis-to-cure-a-liver-transplant-miracle',
                'body' => <<<'BODY'
Al Nas Hospital shared a patient story from its liver-transplant program, describing a journey from crisis toward recovery and renewed hope.

The hospital presented the story as a reminder of the importance of specialized teams, continued treatment, and community support for patients who need complex care.
BODY,
            ],
            [
                'title' => 'Al Nas Hospital\'s Clinical Research Center Officially Accredited',
                'excerpt' => 'The hospital\'s Clinical Research Center received official registration to conduct clinical trials under Egyptian law.',
                'published_at' => '2026-07-21 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/71-al-nas-hospitals-clinical-research-center-officially-accredited',
                'body' => <<<'BODY'
Al Nas Hospital announced the official registration of its Research Center as a Clinical Research Center by the Supreme Council for Review of Clinical Medical Research Ethics.

The registration authorizes the center to conduct clinical trials in accordance with the Egyptian Law for Regulating Clinical Medical Research. The hospital said the milestone supports patient safety, ethical practice, scientific integrity, and the development of locally sourced clinical evidence.
BODY,
            ],
            [
                'title' => 'Acute Care by the American Association for Respiratory Care',
                'excerpt' => 'Al Nas Hospital received the 2027–2028 APEX Designation for International Acute Care from the AARC.',
                'published_at' => '2026-09-21 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/76-acute-care-by-the-american-association-for-respiratory-care',
                'body' => <<<'BODY'
Al Nas Hospital announced that it received the 2027–2028 APEX Designation for International Acute Care from the American Association for Respiratory Care.

The hospital described the designation as recognition of its Respiratory Therapy Department's clinical competence, patient safety, evidence-based practice, education, and continuous improvement. The program also supports specialized neonatal and pediatric critical care and professional development opportunities.
BODY,
            ],
            [
                'title' => 'Al Nas Burn Connect 2026 | Comprehensive Burn Care Conference',
                'excerpt' => 'Al Nas Hospital hosted an integrated medical conference dedicated to burn care and recovery.',
                'published_at' => '2026-10-14 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/90-al-nas-burn-connect-2026-comprehensive-burn-care-conference',
                'body' => <<<'BODY'
Al Nas Hospital announced the successful hosting of Al Nas Burn Connect 2026, an integrated medical conference dedicated to burn care and recovery.

The event brought together Egyptian and international medical experts, surgeons, and specialized healthcare professionals. Scientific panels and workshops addressed treatment, surgical innovation, and holistic strategies for patient care.
BODY,
            ],
            [
                'title' => 'Multidisciplinary Clinics for Gastrointestinal Patients',
                'excerpt' => 'Al Nas Hospital launched multidisciplinary clinics that coordinate care for patients with gastrointestinal conditions.',
                'published_at' => '2026-12-01 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/95-multidisciplinary-clinics-for-gastrointestinal-patients',
                'body' => <<<'BODY'
Al Nas Hospital launched Multidisciplinary Team Clinics to bring physicians and medical experts from different specialties together to discuss cases and build coordinated treatment plans.

The clinics include gastrointestinal oncology, esophageal and upper gastrointestinal disorders, ulcerative colitis, and gastrointestinal motility disorders and short bowel syndrome. The hospital said the model helps patients receive unified, individualized decisions without visiting multiple clinics separately.
BODY,
            ],
            [
                'title' => 'Al Nas Hospital Receives APEX Accreditation',
                'excerpt' => 'The Respiratory Care Department received APEX Accreditation from the American Association for Respiratory Care.',
                'published_at' => '2026-12-05 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/106-%D9%85%D8%B3%D8%AA%D8%B4%D9%81%D9%89-%D8%A7%D9%84%D9%86%D8%A7%D8%B3-%D8%AA%D8%AD%D8%B5%D8%AF-%D8%A7%D8%B9%D8%AA%D9%85%D8%A7%D8%AF-apex-%D8%A7%D9%84%D8%A3%D9%85%D8%B1%D9%8A%D9%83%D9%8A',
                'body' => <<<'BODY'
Al Nas Hospital announced that its Respiratory Care Department received APEX Accreditation from the American Association for Respiratory Care for 2027–2028 under the International Acute Care category.

The accreditation recognizes quality standards and professional practices in respiratory care. The hospital credited its Respiratory Care Team's continued work to advance the specialty and improve patient care.
BODY,
            ],
            [
                'title' => 'Al Nas Hospital Represents Egypt at International Cardiology Conference in China',
                'excerpt' => 'Al Nas Hospital presented Egyptian experience in complex coronary interventions at an international conference in Beijing.',
                'published_at' => '2026-12-15 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/117-al-nas-hospital-represents-egypt-at-international-cardiology-conference-in-china',
                'body' => <<<'BODY'
Prof. Dr. Amir Anwar, Consultant of Cardiology and Cardiac Catheterization and Director of Al Nas Hospital's Chronic Total Occlusion Program, represented Egypt and the hospital at an international conference on complex coronary interventions and chronic total occlusions in Beijing.

He presented complex cases treated at Al Nas Hospital and chaired scientific sessions. The hospital said its CTO program had treated approximately 300 patients with a success rate of nearly 90% at the time of publication.
BODY,
            ],
            [
                'title' => 'QNB Egypt Supports Al Nas Hospital\'s Cardiac Care Units',
                'excerpt' => 'QNB Egypt supported Al Nas Hospital\'s cardiac intensive care and catheterization units with medical equipment funding.',
                'published_at' => '2026-07-19 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/63-qnb-bank',
                'body' => <<<'BODY'
Al Nas Hospital welcomed a QNB Egypt delegation and thanked the bank for supporting its cardiac care units.

The contribution funded a medical device for the Cardiac Intensive Care Unit and Cardiac Catheterization Unit. The hospital said the partnership would strengthen medical teams and support diagnostic and treatment services for heart patients.
BODY,
            ],
            [
                'title' => 'ECC Knowledge Group Scholarships for Al Nas Hospital Teams',
                'excerpt' => 'A cooperation protocol provided 30 fully funded MBA and DBA scholarships for Al Nas Hospital employees.',
                'published_at' => '2026-07-19 10:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/66-ecc-knowledge-group',
                'body' => <<<'BODY'
ECC Knowledge Group and Al Nas Hospital signed a cooperation protocol supporting education and professional development.

The protocol includes 30 fully funded scholarships for hospital employees across internationally accredited postgraduate programs, including MBA and DBA scholarships. The partnership aims to strengthen medical and administrative leadership and support continued delivery of healthcare and humanitarian services.
BODY,
            ],
            [
                'title' => 'Ministry of Youth and Sports Supports Diabetes Awareness',
                'excerpt' => 'Al Nas Hospital thanked the Ministry of Youth and Sports for supporting its International Diabetes Day awareness activities.',
                'published_at' => '2026-07-21 10:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/73-ministry-of-youth-and-sports',
                'body' => <<<'BODY'
Al Nas Hospital expressed its appreciation to the Ministry of Youth and Sports for supporting its International Diabetes Day awareness activities.

The hospital said the ministry's presence, support, and coordination helped strengthen the event and deepen its impact. The initiative reflects the value of partnerships that make health awareness more accessible to communities.
BODY,
            ],
            [
                'title' => 'Celebrating International Nurses Day',
                'excerpt' => 'Al Nas Hospital honored its nursing teams for compassionate, safe, and high-quality patient care.',
                'published_at' => '2026-07-19 11:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/60-celebrating-international-nurses-day',
                'body' => <<<'BODY'
Al Nas Hospital celebrated International Nurses Day by honoring the Nursing Department and nursing staff for their role in safe, compassionate, and high-quality healthcare.

The celebration recognized nursing leadership, teamwork, commitment to patient safety, and continuous professional development. The hospital described nurses as essential partners in its medical and humanitarian mission.
BODY,
            ],
            [
                'title' => 'Elano Partnership Supports Patients and Medical Teams',
                'excerpt' => 'Al Nas Hospital thanked Elano for supporting the hospital as its exclusive drinking-water sponsor.',
                'published_at' => '2026-07-19 12:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/61-elano',
                'body' => <<<'BODY'
Al Nas Hospital thanked Elano for its continued support and generous contribution as the hospital's exclusive drinking-water sponsor.

The hospital said the partnership helps provide clean and healthy drinking water for patients and members of the medical team and reflects the value of sustained community support.
BODY,
            ],
            [
                'title' => 'Al Nas Hospital Signs Cooperation Protocol with Al Hoda',
                'excerpt' => 'Al Nas Hospital signed a cooperation protocol with Al Hoda Company for Trading and Supplies.',
                'published_at' => '2026-07-19 13:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/65-al-hoda-company-for-trading-and-supplies',
                'body' => <<<'BODY'
Al Nas Hospital signed a cooperation protocol with Al Hoda Company for Trading and Supplies to strengthen collaboration between private-sector institutions and the healthcare sector.

The partnership aims to support the medical system, contribute to high standards of healthcare, and create a positive and sustainable impact for patients and the wider community.
BODY,
            ],
            [
                'title' => 'Ambassador Alaa Youssef Visits Al Nas Hospital',
                'excerpt' => 'A visit highlighted Al Nas Hospital\'s medical innovation and its role in providing free healthcare.',
                'published_at' => '2026-07-19 14:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/62-ambassador-alaa-youssef-visits-al-nas-hospital',
                'body' => <<<'BODY'
Ambassador Alaa Youssef, Chairman of the State Information Service, visited Al Nas Hospital and toured its medical departments and facilities.

The tour included the Liver Transplant Unit, Clinical Research Center, Burns Unit, medical museum, and radiology units. The visit also included meetings with medical and administrative teams and conversations with patients and children receiving care.
BODY,
            ],
            [
                'title' => 'Omar Khairat Brings Joy to Al Nas Hospital Children',
                'excerpt' => 'Musician Omar Khairat visited Al Nas Hospital and shared moments of happiness with children and hospital staff.',
                'published_at' => '2026-07-19 15:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/64-omar-khairat',
                'body' => <<<'BODY'
Al Nas Hospital welcomed musician Omar Khairat, who surprised children and hospital staff with moments filled with happiness and hope.

The hospital expressed its appreciation for the humanitarian visit and the positive memories it created for children and everyone at the hospital.
BODY,
            ],
            [
                'title' => 'BUE Students Explore Medical History and Life-Saving Skills',
                'excerpt' => 'British University in Egypt students visited Al Nas Hospital for medical learning, CPR training, and community engagement.',
                'published_at' => '2026-11-19 09:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/98-the-british-university-bue',
                'body' => <<<'BODY'
Al Nas Hospital welcomed students from the British University in Egypt for an educational visit combining medical knowledge, practical training, and community engagement.

Students toured medical departments, explored the Medical History Hall, received basic first-aid and CPR training, and visited young patients with gifts and toys. The visit supported awareness, volunteerism, and community solidarity.
BODY,
            ],
            [
                'title' => 'MSA Students Visit Al Nas Hospital',
                'excerpt' => 'MSA students learned about medical history, first aid, CPR, and the role of charitable healthcare institutions.',
                'published_at' => '2026-11-19 10:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/99-october-university-for-modern-sciences-and-arts-msa',
                'body' => <<<'BODY'
Al Nas Hospital welcomed students from the October University for Modern Sciences and Arts for an educational and humanitarian visit.

The students toured departments, explored the Medical History Hall, practiced first aid and CPR, and visited young patients with gifts and toys. The hospital said the initiative promotes awareness, volunteerism, and social responsibility.
BODY,
            ],
            [
                'title' => 'French International School Students Visit Al Nas Hospital',
                'excerpt' => 'Students from the French International School in Al Rehab combined medical learning, first-aid training, and humanitarian action.',
                'published_at' => '2026-11-19 11:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/100-the-french-international-school',
                'body' => <<<'BODY'
Al Nas Hospital welcomed students from the French International School in Al Rehab for an educational and community-focused visit.

The students explored medical history, toured hospital departments, completed first-aid and CPR training, and visited young patients with gifts and toys. The hospital described the visit as part of its work to encourage volunteerism and humanitarian responsibility among younger generations.
BODY,
            ],
            [
                'title' => 'University of Hertfordshire Students Visit Al Nas Hospital',
                'excerpt' => 'University of Hertfordshire students combined medical awareness, life-saving skills, and humanitarian activities during their visit.',
                'published_at' => '2026-11-19 12:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/101-university-of-hertfordshire',
                'body' => <<<'BODY'
Al Nas Hospital welcomed students from the University of Hertfordshire in Egypt for a visit focused on medical awareness, practical learning, and community engagement.

Students toured departments, explored the Medical History Hall, received first-aid and CPR training, and spent time with young patients. The visit supported collaboration between healthcare and educational institutions and promoted humanitarian values.
BODY,
            ],
            [
                'title' => 'Every Child Deserves a Chance',
                'excerpt' => 'Al Nas Hospital shared Ziad Mohamed\'s story to highlight the impact of treatment and community support for children.',
                'published_at' => '2026-05-10 12:00:00',
                'source_url' => 'https://alnas-hospital.com/newsrooms/8-every-child-deserves-a-chance',
                'body' => <<<'BODY'
Ziad Mohamed is one of the thousands of children treated by Al Nas Hospital. The hospital shared his story as an example of how medical care and community support can change a child's life.

The message invites supporters to help more children receive the treatment and care they need.
BODY,
            ],
        ];

        foreach ($articles as $data) {
            $article = Article::query()->firstOrNew([
                'hospital_id' => 1,
                'title' => $data['title'],
            ]);

            $article->fill([
                'excerpt' => $data['excerpt'],
                'body' => $data['body'].'\n\nSource: Official Al Nas Hospital newsroom\n'.$data['source_url'],
                'hospital_id' => 1,
                'status' => 'published',
                'published_at' => $data['published_at'],
            ]);
            $article->save();
        }
    }
}
