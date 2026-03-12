const { GetObjectCommand, S3Client } = require("@aws-sdk/client-s3");

// Cliente S3
const s3Client = new S3Client({});

exports.handler = async (event) => {
    // Obtém o nome do bucket e a chavedo arquivo do evento
    const bucket = event.Records[0].s3.bucket.name;
    const key = decodeURIComponent(event.Records[0].s3.object.key.replace(/\+/g, " "));

    try {
        // busca o arquivo no s3
        const getObjectParams = {
            Bucket: bucket,
            Key: key
        };

        const response = await s3Client.send(new GetObjectCommand(getObjectParams));


        // Converte o corpo da resposta para texto
        const content = await response.Body.transformToString();

        console.log("Conteúdo do arquivo:", content);

        return {
            statusCode: 200,
            body: JSON.stringify({
                message: "Arquivo lido com sucesso!"
            })
        };
    } catch (error) {
        console.log("Erro ao ler arquivo do s3:", error);
        throw error;
    }

};
