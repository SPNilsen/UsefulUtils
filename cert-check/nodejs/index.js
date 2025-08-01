const { checkCertificates } = require('./certChecker');

(async () => {
    const sites = [
        'https://expired.badssl.com',
        'https://google.com',
        'https://microsoft.com',
        'https://trace3.com'
    ];
    const alertThreshold = 60;

    const results = await checkCertificates(sites, alertThreshold);
    console.log(JSON.stringify(results, null, 2));
})();
