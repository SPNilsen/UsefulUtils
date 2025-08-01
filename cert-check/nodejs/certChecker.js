const tls = require('tls');
const url = require('url');

/**
 * Checks SSL certificate expiration for a list of HTTPS websites.
 *
 * @param {string[]} sites - Array of HTTPS URLs (e.g. ["https://example.com"]).
 * @param {number} alertThresholdDays - Number of days before expiration to trigger a warning.
 * @returns {Promise<Array>} Resolves to an array of result objects for each site.
 */
async function checkCertificates(sites, alertThresholdDays = 30) {
    const checkSite = (siteUrl) => {
        return new Promise((resolve) => {
            try {
                const { hostname, port } = new url.URL(siteUrl);
                const options = {
                    host: hostname,
                    port: port || 443,
                    servername: hostname,
                    rejectUnauthorized: false,
                    timeout: 5000
                };

                const socket = tls.connect(options, () => {
                    const cert = socket.getPeerCertificate();
                    socket.end();

                    if (!cert || !cert.valid_to) {
                        return resolve({
                            site: siteUrl,
                            status: 'error',
                            message: 'No certificate info found.'
                        });
                    }

                    const expirationDate = new Date(cert.valid_to);
                    const daysLeft = Math.floor((expirationDate - new Date()) / (1000 * 60 * 60 * 24));

                    let status = 'valid';
                    if (daysLeft < 0) {
                        status = 'expired';
                    } else if (daysLeft <= alertThresholdDays) {
                        status = 'expiring';
                    }

                    resolve({
                        site: siteUrl,
                        status,
                        daysRemaining: daysLeft,
                        expiresOn: expirationDate.toISOString()
                    });
                });

                socket.on('error', (err) => {
                    resolve({
                        site: siteUrl,
                        status: 'error',
                        message: err.message
                    });
                });
            } catch (err) {
                resolve({
                    site: siteUrl,
                    status: 'error',
                    message: err.message
                });
            }
        });
    };

    const results = await Promise.all(sites.map(site => checkSite(site)));
    return results;
}

module.exports = { checkCertificates };